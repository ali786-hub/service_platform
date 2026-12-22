import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/config/api_config.dart';
import '../models/taskly_models.dart';
import 'taskly_repository.dart';

typedef _Json = Map<String, dynamic>;

class TasklyApiException implements Exception {
  const TasklyApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

class HttpTasklyRepository implements TasklyRepository {
  HttpTasklyRepository(
      {http.Client? client, String baseUrl = ApiConfig.baseUrl})
      : _client = client ?? http.Client(),
        _baseUrl = baseUrl.replaceFirst(RegExp(r'/+$'), '');

  final http.Client _client;
  final String _baseUrl;
  String? _token;
  String? _userId;
  UserRole _role = UserRole.client;

  String get _actor =>
      _userId ?? (throw const TasklyApiException('Sign in first.'));
  bool get signedIn => _token != null;
  void close() => _client.close();
  void setRole(UserRole role) => _role = role;

  Future<_Json> _request(String method, String path, [_Json? payload]) async {
    final request = http.Request(method, Uri.parse('$_baseUrl/api/v1$path'));
    if (_token != null) request.headers['Authorization'] = 'Bearer $_token';
    if (payload != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(payload);
    }
    final response = await _client
        .send(request)
        .then(http.Response.fromStream)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode == 204) return {};
    final rawBody = utf8.decode(response.bodyBytes).trim();
    _Json? result;
    if (rawBody.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawBody);
        if (decoded is _Json) {
          result = decoded;
        }
      } on FormatException {
        result = null;
      }
    }
    if (response.statusCode >= 400) {
      final detail = result?['detail'];
      final message = detail is String && detail.trim().isNotEmpty
          ? detail
          : 'Taskly could not complete this action (${response.statusCode}).';
      throw TasklyApiException(message);
    }
    if (result == null) {
      throw TasklyApiException(
        'Unexpected response from Taskly server (${response.statusCode}).',
      );
    }
    return result;
  }

  Future<List<T>> _list<T>(
    String path,
    String key,
    T Function(_Json) convert,
  ) async {
    final rows = (await _request('GET', path))[key] as List<dynamic>;
    return rows.cast<_Json>().map(convert).toList();
  }

  Future<void> requestCode(String phone, UserRole role, bool urdu) async {
    await _request('POST', '/auth/otp/request', {
      'phone': phone,
      'active_role': role == UserRole.client ? 'CLIENT' : 'PROVIDER',
      'preferred_language': urdu ? 'ur' : 'en',
    });
  }

  Future<void> signIn(String phone, String code, UserRole role) async {
    final result = await _request('POST', '/auth/otp/verify', {
      'phone': phone,
      'code': code,
    });
    _userId = (result['user'] as _Json)['id'] as String;
    _token = result['access_token'] as String;
    _role = role;
  }

  Future<void> saveWorkerProfile(Map<String, dynamic> profile) async {
    await _request('PUT', '/workers/profile', {...profile, 'user_id': _actor});
  }

  Future<ServiceJob> publishJob(ServiceJob job) async {
    final result = await _request('POST', '/jobs', {
      'client_id': _actor,
      'title': job.titleEn,
      'description': job.descriptionEn,
      'category': categoryCode(job.category),
      'approximate_area': job.approximateArea,
      'budget_min_pkr': job.budgetMinPkr,
      'budget_max_pkr': job.budgetMaxPkr,
      'is_urgent': job.isUrgent,
    });
    return _job(result['job'] as _Json);
  }

  Future<void> respond(String jobId, bool interested) async {
    await _request('POST', '/jobs/$jobId/respond', {
      'worker_id': _actor,
      'action': interested ? 'INTERESTED' : 'SKIP',
    });
  }

  Future<void> undoSkip(String jobId) async {
    await _request('DELETE', '/jobs/$jobId/skip');
  }

  Future<void> requestWorker(String jobId, String workerId) async {
    await _request('POST', '/requests', {
      'job_id': jobId,
      'client_id': _actor,
      'worker_id': workerId,
    });
  }

  Future<void> answerRequest(String id, bool accept) async {
    await _request('POST', '/requests/$id/${accept ? 'accept' : 'decline'}');
  }

  Future<void> updateAssignment(String id, AssignmentStatus status) async {
    await _request('PATCH', '/assignments/$id/status', {
      'status': switch (status) {
        AssignmentStatus.inProgress => 'IN_PROGRESS',
        AssignmentStatus.workDone => 'WORK_DONE',
        AssignmentStatus.completed => 'COMPLETED',
        AssignmentStatus.accepted => 'ACCEPTED',
      },
    });
  }

  Future<void> sendMessage(String assignmentId, String body) async {
    await _request('POST', '/assignments/$assignmentId/messages', {
      'sender_id': _actor,
      'body': body,
    });
  }

  Future<void> markRead(String id) async {
    await _request('PATCH', '/notifications/$id/read');
  }

  @override
  Future<List<ServiceJob>> fetchJobs() => _list(
        _role == UserRole.client
            ? '/jobs/my?client_id=$_actor'
            : '/jobs/feed?worker_id=$_actor',
        'jobs',
        _job,
      );

  @override
  Future<List<WorkerProfile>> fetchInterestedWorkers(String jobId) => _list(
      '/jobs/$jobId/interested',
      'workers',
      (row) => WorkerProfile(
            id: row['user_id'] as String,
            name: _text(row, 'display_name', 'Worker'),
            category: _category(row['primary_category']),
            experienceYears: _int(row, 'experience_years'),
            education: _text(row, 'education', '—'),
            rating: double.tryParse('${row['rating_average']}') ?? 0,
            completedJobs: _int(row, 'completed_jobs_count'),
            skills: (row['skills'] as List<dynamic>).cast<String>(),
            serviceAreas:
                (row['service_areas'] as List<dynamic>).cast<String>(),
            availability: _text(row, 'availability_label', '—'),
            isVerified: row['is_verified'] == true,
            recentReview: '',
          ));

  @override
  Future<List<WorkerRequestItem>> fetchWorkerRequests() => _list(
      '/responses',
      'responses',
      (row) => WorkerRequestItem(
            id: row['id'] as String,
            category: _category(row['category']),
            titleEn: _text(row, 'title'),
            titleUr: _text(row, 'title'),
            areaEn: _text(row, 'approximate_area'),
            areaUr: _text(row, 'approximate_area'),
            distanceKm: 0,
            budgetPkr: _int(row, 'budget_min_pkr'),
            status: switch (row['status']) {
              'SELECTED' => ResponseStatus.selected,
              'NOT_SELECTED' => ResponseStatus.notSelected,
              'CLOSED' => ResponseStatus.closed,
              _ => ResponseStatus.pending,
            },
          ));

  @override
  Future<List<SelectionRequestItem>> fetchIncomingRequests() => _list(
      '/requests/incoming',
      'requests',
      (row) => SelectionRequestItem(
            id: row['id'] as String,
            jobId: row['job_id'] as String,
            serviceTitle: _text(row, 'title'),
            customerName: _text(row, 'customer_name', 'Customer'),
            workerName: _text(row, 'worker_name', 'Worker'),
            approximateArea: _text(row, 'approximate_area'),
            budgetLabel: 'PKR ${_int(row, 'budget_min_pkr')}',
            expiresInLabel: _expiresIn(row['expires_at'] as String),
            note: _text(row, 'note'),
            category: _category(row['category']),
            customerRating: 0,
            customerVerified: false,
            isAccepted: row['status'] == 'ACCEPTED',
            isDeclined:
                row['status'] != 'PENDING' && row['status'] != 'ACCEPTED',
          ));

  @override
  Future<List<ActiveAssignment>> fetchActiveAssignments() => _list(
      '/assignments',
      'assignments',
      (row) => ActiveAssignment(
            id: row['id'] as String,
            jobTitle: _text(row, 'title'),
            customerName: _text(row, 'customer_name', 'Customer'),
            workerName: _text(row, 'worker_name', 'Worker'),
            area: _text(row, 'approximate_area'),
            budgetLabel: 'PKR ${_int(row, 'budget_min_pkr')}',
            status: switch (row['status']) {
              'IN_PROGRESS' => AssignmentStatus.inProgress,
              'WORK_DONE' => AssignmentStatus.workDone,
              'COMPLETED' => AssignmentStatus.completed,
              _ => AssignmentStatus.accepted,
            },
            referenceCode: _text(row, 'reference_code'),
            jobId: row['job_id'] as String,
            category: _category(row['category']),
            scheduledLabel: '—',
            address: _text(row, 'exact_address_private'),
            customerPhone: _text(row, 'customer_phone'),
            completionPhotoName: row['completion_photo_url'] as String?,
          ));

  @override
  Future<List<ChatMessageItem>> fetchMessages(String assignmentId) => _list(
      '/assignments/$assignmentId/messages',
      'messages',
      (row) => ChatMessageItem(
            id: row['id'] as String,
            senderName: _text(row, 'sender_name', 'Taskly user'),
            body: _text(row, 'body'),
            timeLabel: _localTime(row['created_at'] as String),
            isMe: row['sender_id'] == _actor,
          ));

  @override
  Future<List<AppNotificationItem>> fetchNotifications() => _list(
      '/notifications?user_id=$_actor',
      'notifications',
      (row) => AppNotificationItem(
            id: row['id'] as String,
            title: _text(row, 'title'),
            timeLabel: _localTime(row['created_at'] as String),
            isRead: row['is_read'] == true,
          ));

  static ServiceJob _job(_Json row) => ServiceJob(
        id: row['id'] as String,
        referenceCode: _text(row, 'reference_code'),
        titleEn: _text(row, 'title'),
        titleUr: _text(row, 'title'),
        descriptionEn: _text(row, 'description'),
        descriptionUr: _text(row, 'description'),
        category: _category(row['category']),
        approximateArea: _text(row, 'approximate_area'),
        distanceKm: 0,
        budgetMinPkr: _int(row, 'budget_min_pkr'),
        budgetMaxPkr: _int(row, 'budget_max_pkr'),
        postedAgoEn: _localTime(row['created_at'] as String),
        postedAgoUr: _localTime(row['created_at'] as String),
        isUrgent: row['is_urgent'] == true,
        customerName: _text(row, 'customer_name', 'Customer'),
        customerVerified: row['customer_verified'] == true,
        status: switch (row['status']) {
          'WAITING' => JobStatus.waiting,
          'ASSIGNED' => JobStatus.assigned,
          'IN_PROGRESS' => JobStatus.inProgress,
          'COMPLETED' => JobStatus.completed,
          'CLOSED' || 'CANCELLED' => JobStatus.closed,
          _ => JobStatus.open,
        },
        interestedCount: _int(row, 'interested_count'),
      );

  static String categoryCode(ServiceCategory category) =>
      category == ServiceCategory.acRepair
          ? 'AC_REPAIR'
          : category.name.toUpperCase();

  static ServiceCategory _category(Object? value) =>
      ServiceCategory.values.firstWhere(
        (category) => categoryCode(category) == value,
        orElse: () => throw const TasklyApiException(
            'The API returned an unsupported category.'),
      );

  static String _text(_Json row, String key, [String fallback = '']) {
    final value = row[key] as String?;
    return value == null || value.trim().isEmpty ? fallback : value;
  }

  static int _int(_Json row, String key) => (row[key] as num?)?.toInt() ?? 0;

  static String _localTime(String iso) {
    final time = DateTime.parse(iso).toLocal();
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  static String _expiresIn(String iso) {
    final remaining = DateTime.parse(iso).difference(DateTime.now());
    if (remaining.isNegative) return 'Expired';
    return '${remaining.inHours}h ${remaining.inMinutes.remainder(60)}m left';
  }
}
