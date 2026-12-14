/// Centralized named route constants covering all 22 Taskly screens + 16b.
class AppRoutes {
  const AppRoutes._();

  // Member 1 (Hamna) — Screens 01–08: Onboarding & Worker Discovery
  static const String splash = '/';
  static const String languageSelection = '/language';
  static const String roleSelection = '/role';
  static const String phoneEntry = '/phone';
  static const String workerHome = '/worker/home';
  static const String swipeJobFeed = '/worker/swipe';
  static const String jobDetails = '/worker/job-details';
  static const String workerProfileSetup = '/worker/profile-setup';

  // Member 2 (Saif) — Screens 09–16b: Worker Workflow & Customer Job Posting
  static const String workerRequests = '/worker/requests';
  static const String hiringRequests = '/worker/hiring-requests';
  static const String activeWork = '/worker/active-work';
  static const String workProgress = '/worker/work-progress';
  static const String customerHome = '/customer/home';
  static const String selectCategory = '/customer/select-category';
  static const String postJob = '/customer/post-job';
  static const String jobPreview = '/customer/job-preview';
  static const String jobPublished = '/customer/job-published';

  // Member 3 (Ali) — Screens 17–22: Customer Selection & Shared Flows
  static const String interestedWorkers = '/customer/interested-workers';
  static const String workerProfileDetails = '/customer/worker-profile';
  static const String sendSelectionRequest = '/customer/send-selection';
  static const String myJobs = '/customer/my-jobs';
  static const String chatNotifications = '/shared/chat-notifications';
  static const String profileSettings = '/shared/profile-settings';
}
