import 'package:flutter/material.dart';

import '../core/config/api_config.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../models/taskly_models.dart';
import 'http_taskly_repository.dart';
import 'taskly_repository.dart';

/// Central application state uniting all 3 team members' flows (Screens 01–22):
/// - Bilingual Urdu RTL / English LTR switching
/// - Tri-Taste theme engine (Saif Warm Cream / Hamna Obsidian Dark / Ali Sapphire Light)
/// - Worker discovery, requests, hiring offers, active work & 3-step progress
/// - Customer category browse, job posting draft/preview/publish, worker selection & chat
class TasklyController extends ChangeNotifier {
  TasklyController({TasklyRepository? repository})
      : _repo = repository ??
            (ApiConfig.useMockData ? MockTasklyRepository() : HttpTasklyRepository()) {
    if (_live == null) _bootstrap();
  }

  final TasklyRepository _repo;
  HttpTasklyRepository? get _live =>
      _repo is HttpTasklyRepository ? _repo : null;
  bool get isLive => _live != null;
  String? _lastSkippedJobId;
  String? _assignmentId;

  bool _isUrdu = false;
  TasklyThemePreset _themePreset = TasklyThemePreset.warmCream;
  UserRole _role = UserRole.client;
  String _phoneNumber = '+92 300 5550189';
  bool _notificationsEnabled = true;

  List<ServiceJob> jobs = [];
  List<WorkerProfile> interestedWorkers = [];
  List<WorkerRequestItem> workerRequests = [];
  List<SelectionRequestItem> incomingRequests = [];
  List<ActiveAssignment> activeAssignments = [];
  List<ChatMessageItem> messages = [];
  List<AppNotificationItem> notifications = [];

  int _currentSwipeIndex = 0;
  int? _lastSkippedIndex;

  // Customer Job Posting Draft State (Screens 14–16b)
  ServiceCategory selectedPostCategory = ServiceCategory.electrical;
  String draftTitle = '';
  String draftDescription = '';
  String draftArea = 'G-11 Markaz, Islamabad';
  String draftUrgencyEn = 'Today';
  String draftUrgencyUr = 'آج';
  int draftBudgetPkr = 2500;
  String? draftPhotoName;
  ServiceJob? lastPublishedJob;

  bool get isUrdu => _isUrdu;
  TasklyThemePreset get themePreset => _themePreset;
  ThemeMode get themeMode =>
      _themePreset.isDark ? ThemeMode.dark : ThemeMode.light;
  ThemeData get activeTheme => TasklyTheme.themeFor(_themePreset);
  UserRole get role => _role;
  String get phoneNumber => _phoneNumber;
  bool get notificationsEnabled => _notificationsEnabled;
  AppStrings get strings => AppStrings(isUrdu: _isUrdu);
  int get unreadNotificationCount =>
      notifications.where((n) => !n.isRead).length;
  int get openHiringRequestCount =>
      incomingRequests.where((r) => !r.isAccepted && !r.isDeclined).length;

  ServiceJob? get currentSwipeJob =>
      jobs.isNotEmpty && _currentSwipeIndex < jobs.length
          ? jobs[_currentSwipeIndex]
          : null;
  bool get canUndoSwipe => _lastSkippedIndex != null || _lastSkippedJobId != null;

  Future<void> _bootstrap() async {
    jobs = await _repo.fetchJobs();
    interestedWorkers = await _repo.fetchInterestedWorkers('job-1');
    workerRequests = await _repo.fetchWorkerRequests();
    incomingRequests = await _repo.fetchIncomingRequests();
    activeAssignments = await _repo.fetchActiveAssignments();
    messages = await _repo.fetchMessages('asg-1');
    notifications = await _repo.fetchNotifications();
    notifyListeners();
  }

  Future<void> requestLoginCode(String phone) async {
    await _live?.requestCode(phone.replaceAll(' ', ''), role, isUrdu);
  }

  Future<void> signIn(String phone, String code) async {
    await _live?.signIn(phone.replaceAll(' ', ''), code, role);
    setPhoneNumber(phone);
    if (isLive) await refreshLive();
  }

  Future<void> refreshLive({bool includeMessages = false, String? assignmentId}) async {
    if (_live?.signedIn != true) return;
    jobs = await _repo.fetchJobs();
    _currentSwipeIndex = 0;
    if (role == UserRole.provider) {
      workerRequests = await _repo.fetchWorkerRequests();
      incomingRequests = await _repo.fetchIncomingRequests();
    } else {
      workerRequests = [];
      incomingRequests = [];
    }
    activeAssignments = await _repo.fetchActiveAssignments();
    notifications = await _repo.fetchNotifications();
    if (includeMessages) {
      _assignmentId = assignmentId ?? activeAssignments.firstOrNull?.id;
      messages = _assignmentId == null ? [] : await _repo.fetchMessages(_assignmentId!);
    }
    notifyListeners();
  }

  Future<void> loadInterestedWorkers(String jobId) async {
    if (!isLive) return;
    interestedWorkers = [];
    notifyListeners();
    interestedWorkers = await _repo.fetchInterestedWorkers(jobId);
    notifyListeners();
  }

  Future<void> saveWorkerProfile({
    required String name,
    required ServiceCategory category,
    required List<String> skills,
    required int years,
    required bool available,
  }) async {
    await _live?.saveWorkerProfile({
      'display_name': name.trim(),
      'primary_category': HttpTasklyRepository.categoryCode(category),
      'skills': skills,
      'experience_years': years,
      'is_available': available,
    });
  }

  @override
  void dispose() {
    _live?.close();
    super.dispose();
  }

  void setLanguage(bool urdu) {
    if (_isUrdu == urdu) return;
    _isUrdu = urdu;
    notifyListeners();
  }

  void toggleLanguage() => setLanguage(!_isUrdu);

  void setThemePreset(TasklyThemePreset preset) {
    if (_themePreset == preset) return;
    _themePreset = preset;
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    setThemePreset(
      mode == ThemeMode.dark
          ? TasklyThemePreset.obsidianDark
          : TasklyThemePreset.sapphireLight,
    );
  }

  Future<void> setRole(UserRole nextRole) async {
    _role = nextRole;
    _live?.setRole(nextRole);
    notifyListeners();
    if (isLive) await refreshLive();
  }

  void setPhoneNumber(String phone) {
    _phoneNumber = phone;
    notifyListeners();
  }

  void setNotificationsEnabled(bool value) {
    _notificationsEnabled = value;
    notifyListeners();
  }

  Future<void> swipeJob({required bool interested, ServiceJob? selectedJob}) async {
    final job = selectedJob ?? currentSwipeJob;
    if (job == null) return;
    final live = _live;
    if (live != null) {
      await live.respond(job.id, interested);
      _lastSkippedJobId = interested ? null : job.id;
      await refreshLive();
      return;
    }
    if (interested) {
      workerRequests.insert(
        0,
        WorkerRequestItem(
          id: 'r-${DateTime.now().millisecondsSinceEpoch}',
          category: job.category,
          titleEn: job.titleEn,
          titleUr: job.titleUr,
          areaEn: job.approximateArea,
          areaUr: job.approximateArea,
          distanceKm: job.distanceKm,
          budgetPkr: job.budgetMinPkr,
          status: ResponseStatus.pending,
        ),
      );
    }
    _lastSkippedIndex = interested ? null : _currentSwipeIndex;
    _currentSwipeIndex = (_currentSwipeIndex + 1) % jobs.length;
    notifyListeners();
  }

  Future<void> undoLastSwipe() async {
    final jobId = _lastSkippedJobId;
    if (jobId != null) {
      await _live!.undoSkip(jobId);
      _lastSkippedJobId = null;
      await refreshLive();
      return;
    }
    if (_lastSkippedIndex == null) return;
    _currentSwipeIndex = _lastSkippedIndex!;
    _lastSkippedIndex = null;
    notifyListeners();
  }

  void selectCategoryForPost(ServiceCategory category) {
    selectedPostCategory = category;
    notifyListeners();
  }

  void updateJobDraft({
    String? title,
    String? description,
    String? area,
    String? urgencyEn,
    String? urgencyUr,
    int? budgetPkr,
    String? photoName,
    bool clearPhoto = false,
  }) {
    if (title != null) draftTitle = title;
    if (description != null) draftDescription = description;
    if (area != null) draftArea = area;
    if (urgencyEn != null) draftUrgencyEn = urgencyEn;
    if (urgencyUr != null) draftUrgencyUr = urgencyUr;
    if (budgetPkr != null) draftBudgetPkr = budgetPkr;
    if (clearPhoto) {
      draftPhotoName = null;
    } else if (photoName != null) {
      draftPhotoName = photoName;
    }
    notifyListeners();
  }

  Future<ServiceJob> publishDraftJob() async {
    final codeNum = 4830 + jobs.length;
    var created = ServiceJob(
      id: 'job-${DateTime.now().millisecondsSinceEpoch}',
      referenceCode: '#TSK-$codeNum',
      titleEn: draftTitle.trim().isEmpty
          ? selectedPostCategory.quickTitles.first
          : draftTitle.trim(),
      titleUr: draftTitle.trim().isEmpty
          ? selectedPostCategory.labelUr
          : draftTitle.trim(),
      descriptionEn: draftDescription.trim().isEmpty
          ? 'Looking for a verified ${selectedPostCategory.labelEn.toLowerCase()} professional in $draftArea.'
          : draftDescription.trim(),
      descriptionUr: draftDescription.trim().isEmpty
          ? '$draftArea میں تصدیق شدہ ${selectedPostCategory.labelUr} کاریگر درکار ہے۔'
          : draftDescription.trim(),
      category: selectedPostCategory,
      approximateArea: draftArea.trim().isEmpty ? 'G-11 Markaz, Islamabad' : draftArea.trim(),
      distanceKm: 1.5,
      budgetMinPkr: draftBudgetPkr,
      budgetMaxPkr: draftBudgetPkr,
      postedAgoEn: 'Just now',
      postedAgoUr: 'ابھی',
      isUrgent: draftUrgencyEn == 'Today',
      customerName: 'Ayesha K.',
      customerVerified: true,
      status: JobStatus.open,
      interestedCount: 0,
      photoName: draftPhotoName,
      urgencyLabelEn: draftUrgencyEn,
      urgencyLabelUr: draftUrgencyUr,
    );
    final live = _live;
    if (live != null) {
      created = await live.publishJob(created);
      lastPublishedJob = created;
      jobs.insert(0, created);
      notifyListeners();
      return created;
    }
    jobs.insert(0, created);
    lastPublishedJob = created;
    notifications.insert(
      0,
      AppNotificationItem(
        id: 'n-${DateTime.now().millisecondsSinceEpoch}',
        title: 'Job ${created.referenceCode} (${created.titleEn}) is now live!',
        timeLabel: 'Just now',
      ),
    );
    notifyListeners();
    return created;
  }

  void resetJobDraft() {
    draftTitle = '';
    draftDescription = '';
    draftPhotoName = null;
    notifyListeners();
  }

  Future<void> sendSelectionRequest(WorkerProfile worker, ServiceJob job) async {
    final live = _live;
    if (live != null) {
      await live.requestWorker(job.id, worker.id);
      await refreshLive();
      return;
    }
    final idx = jobs.indexWhere((j) => j.id == job.id);
    if (idx != -1) {
      jobs[idx] = jobs[idx].copyWith(
        status: JobStatus.waiting,
        assignedWorkerName: worker.name,
      );
    }
    incomingRequests.insert(
      0,
      SelectionRequestItem(
        id: 'sr-${DateTime.now().millisecondsSinceEpoch}',
        jobId: job.id,
        serviceTitle: job.titleEn,
        customerName: job.customerName,
        workerName: worker.name,
        approximateArea: job.approximateArea,
        budgetLabel: job.budgetLabel,
        expiresInLabel: '02:00:00 left',
        note: 'Selection request sent via Taskly.',
        category: job.category,
      ),
    );
    notifications.insert(
      0,
      AppNotificationItem(
        id: 'n-${DateTime.now().millisecondsSinceEpoch}',
        title: 'Selection request sent to ${worker.name} for ${job.titleEn}',
        timeLabel: 'Just now',
      ),
    );
    notifyListeners();
  }

  Future<void> acceptHiringRequest(String requestId) async {
    final live = _live;
    if (live != null) {
      await live.answerRequest(requestId, true);
      await refreshLive();
      return;
    }
    final idx = incomingRequests.indexWhere((r) => r.id == requestId);
    if (idx == -1) return;
    final req = incomingRequests[idx];
    incomingRequests[idx] = req.copyWith(isAccepted: true);
    activeAssignments.insert(
      0,
      ActiveAssignment(
        id: 'asg-${DateTime.now().millisecondsSinceEpoch}',
        referenceCode: '#TSK-${4850 + activeAssignments.length}',
        jobTitle: req.serviceTitle,
        customerName: req.customerName,
        workerName: req.workerName,
        area: req.approximateArea,
        budgetLabel: req.budgetLabel,
        status: AssignmentStatus.accepted,
        category: req.category,
        scheduledLabel: 'Today, 5:00 PM',
        contactUnlocked: true,
        address: 'House 8, Street 11, ${req.approximateArea}',
        customerPhone: '+92 300 5550199',
      ),
    );
    notifications.insert(
      0,
      AppNotificationItem(
        id: 'n-${DateTime.now().millisecondsSinceEpoch}',
        title: 'Accepted ${req.serviceTitle} from ${req.customerName}. Contact unlocked.',
        timeLabel: 'Just now',
      ),
    );
    notifyListeners();
  }

  Future<void> declineHiringRequest(String requestId) async {
    final live = _live;
    if (live != null) {
      await live.answerRequest(requestId, false);
      await refreshLive();
      return;
    }
    final idx = incomingRequests.indexWhere((r) => r.id == requestId);
    if (idx == -1) return;
    incomingRequests[idx] = incomingRequests[idx].copyWith(isDeclined: true);
    notifyListeners();
  }

  Future<void> updateAssignmentStatus(String assignmentId, AssignmentStatus next) async {
    final live = _live;
    if (live != null) {
      await live.updateAssignment(assignmentId, next);
      await refreshLive();
      return;
    }
    final idx = activeAssignments.indexWhere((a) => a.id == assignmentId);
    if (idx != -1) {
      activeAssignments[idx] = activeAssignments[idx].copyWith(status: next);
      notifyListeners();
    }
  }

  void attachCompletionPhoto(String assignmentId, String photoName) {
    final idx = activeAssignments.indexWhere((a) => a.id == assignmentId);
    if (idx != -1) {
      activeAssignments[idx] =
          activeAssignments[idx].copyWith(completionPhotoName: photoName);
      notifyListeners();
    }
  }

  Future<void> sendMessage(String body) async {
    if (body.trim().isEmpty) return;
    final live = _live;
    if (live != null) {
      final assignmentId = _assignmentId;
      if (assignmentId == null) {
        throw const TasklyApiException('Chat unlocks once a worker accepts a hiring request.');
      }
      await live.sendMessage(assignmentId, body.trim());
      messages = await _repo.fetchMessages(assignmentId);
      notifyListeners();
      return;
    }
    messages.add(
      ChatMessageItem(
        id: 'm-${DateTime.now().millisecondsSinceEpoch}',
        senderName: _role == UserRole.client ? 'Ayesha K.' : 'Ali Ahmed',
        body: body.trim(),
        timeLabel: 'Now',
        isMe: true,
      ),
    );
    notifyListeners();
  }

  Future<void> markNotificationRead(String id) async {
    await _live?.markRead(id);
    final idx = notifications.indexWhere((n) => n.id == id);
    if (idx != -1) {
      notifications[idx] = notifications[idx].copyWith(isRead: true);
      notifyListeners();
    }
  }
}

class TasklyScope extends InheritedNotifier<TasklyController> {
  static final _actionsInProgress = <Object>{};
  const TasklyScope({
    super.key,
    required TasklyController controller,
    required super.child,
  }) : super(notifier: controller);

  static TasklyController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<TasklyScope>();
    assert(scope != null, 'TasklyScope not found in widget tree');
    return scope!.notifier!;
  }

  static Future<bool> perform(BuildContext context, Future<void> Function() action) async {
    final Object actionKey = context;
    if (!_actionsInProgress.add(actionKey)) return false;
    try {
      await action();
      return context.mounted;
    } on TasklyApiException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
      }
      return false;
    } on Exception {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not reach Taskly. Try again.')),
        );
      }
      return false;
    } finally {
      _actionsInProgress.remove(actionKey);
    }
  }
}
