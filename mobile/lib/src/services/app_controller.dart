import 'package:flutter/material.dart';

import '../core/config/api_config.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../models/taskly_models.dart';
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
    _bootstrap();
  }

  final TasklyRepository _repo;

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
  bool get canUndoSwipe => _lastSkippedIndex != null;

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
    final job = currentSwipeJob;
    if (job == null) return;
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

  void undoLastSwipe() {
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

  ServiceJob publishDraftJob() {
    final codeNum = 4830 + jobs.length;
    final created = ServiceJob(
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

  void sendSelectionRequest(WorkerProfile worker, ServiceJob job) {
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

  void acceptHiringRequest(String requestId) {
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

  void declineHiringRequest(String requestId) {
    final idx = incomingRequests.indexWhere((r) => r.id == requestId);
    if (idx == -1) return;
    incomingRequests[idx] = incomingRequests[idx].copyWith(isDeclined: true);
    notifyListeners();
  }

  void updateAssignmentStatus(String assignmentId, AssignmentStatus next) {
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
