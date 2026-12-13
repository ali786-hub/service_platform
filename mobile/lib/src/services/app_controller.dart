import 'package:flutter/material.dart';

import '../core/config/api_config.dart';
import '../core/l10n/app_strings.dart';
import '../models/taskly_models.dart';
import 'taskly_repository.dart';

/// Central application state managing Urdu/English RTL switching, dual theme
/// mode (Hamna Dark / Ali Light), role switching, swipe feed, bookings, and chat.
class TasklyController extends ChangeNotifier {
  TasklyController({TasklyRepository? repository})
      : _repo = repository ??
            (ApiConfig.useMockData ? MockTasklyRepository() : HttpTasklyRepository()) {
    _bootstrap();
  }

  final TasklyRepository _repo;

  bool _isUrdu = true;
  ThemeMode _themeMode = ThemeMode.dark;
  UserRole _role = UserRole.client;
  String _phoneNumber = '+92 300 •••••89';
  bool _notificationsEnabled = true;

  List<ServiceJob> jobs = [];
  List<WorkerProfile> interestedWorkers = [];
  List<SelectionRequestItem> incomingRequests = [];
  List<ActiveAssignment> activeAssignments = [];
  List<ChatMessageItem> messages = [];
  List<AppNotificationItem> notifications = [];

  int _currentSwipeIndex = 0;
  int? _lastSkippedIndex;
  ServiceCategory selectedPostCategory = ServiceCategory.electrical;
  ServiceJob? draftJob;

  bool get isUrdu => _isUrdu;
  ThemeMode get themeMode => _themeMode;
  UserRole get role => _role;
  String get phoneNumber => _phoneNumber;
  bool get notificationsEnabled => _notificationsEnabled;
  AppStrings get strings => AppStrings(isUrdu: _isUrdu);
  int get unreadNotificationCount => notifications.where((n) => !n.isRead).length;

  ServiceJob? get currentSwipeJob =>
      jobs.isNotEmpty && _currentSwipeIndex < jobs.length ? jobs[_currentSwipeIndex] : null;
  bool get canUndoSwipe => _lastSkippedIndex != null;

  Future<void> _bootstrap() async {
    jobs = await _repo.fetchJobs();
    interestedWorkers = await _repo.fetchInterestedWorkers('job-1');
    incomingRequests = await _repo.fetchIncomingRequests();
    activeAssignments = await _repo.fetchActiveAssignments();
    messages = await _repo.fetchMessages('asg-1');
    notifications = await _repo.fetchNotifications();
    notifyListeners();
  }

  void setLanguage(bool urdu) {
    if (_isUrdu == urdu) return;
    _isUrdu = urdu;
    notifyListeners();
  }

  void toggleLanguage() => setLanguage(!_isUrdu);

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  void setRole(UserRole nextRole) {
    _role = nextRole;
    notifyListeners();
  }

  void setPhoneNumber(String phone) {
    _phoneNumber = phone;
    notifyListeners();
  }

  void setNotificationsEnabled(bool value) {
    _notificationsEnabled = value;
    notifyListeners();
  }

  void swipeJob({required bool interested}) {
    if (currentSwipeJob == null) return;
    _lastSkippedIndex = interested ? null : _currentSwipeIndex;
    _currentSwipeIndex = (_currentSwipeIndex + 1) % jobs.length;
    notifyListeners();
  }

  void undoLastSwipe() {
    if (_lastSkippedIndex == null) return;
    _currentSwipeIndex = _lastSkippedIndex!;
    _lastSkippedIndex = null;
    notifyListeners();
  }

  void sendSelectionRequest(WorkerProfile worker, ServiceJob job) {
    final idx = jobs.indexWhere((j) => j.id == job.id);
    if (idx != -1) {
      jobs[idx] = jobs[idx].copyWith(
        status: JobStatus.waiting,
        assignedWorkerName: worker.name,
      );
    }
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

  void publishDraftJob(ServiceJob newJob) {
    jobs.insert(0, newJob);
    draftJob = null;
    notifyListeners();
  }

  void updateAssignmentStatus(String assignmentId, AssignmentStatus next) {
    final idx = activeAssignments.indexWhere((a) => a.id == assignmentId);
    if (idx != -1) {
      activeAssignments[idx] = activeAssignments[idx].copyWith(status: next);
      notifyListeners();
    }
  }

  void sendMessage(String body) {
    if (body.trim().isEmpty) return;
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

  void markNotificationRead(String id) {
    final idx = notifications.indexWhere((n) => n.id == id);
    if (idx != -1) {
      notifications[idx] = notifications[idx].copyWith(isRead: true);
      notifyListeners();
    }
  }
}

class TasklyScope extends InheritedNotifier<TasklyController> {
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
}
