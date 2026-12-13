import 'package:flutter/material.dart';

import '../../features/auth/auth_screens.dart';
import '../../features/customer/customer_selection_screens.dart';
import '../../features/saif_placeholders/pending_member_screen.dart';
import '../../features/shared/shared_screens.dart';
import '../../features/worker/worker_discovery_screens.dart';
import '../../models/taskly_models.dart';

/// Canonical named routes for all 22 Taskly screens.
class AppRoutes {
  // Member 1 (Hamna): 01–08
  static const splash = '/';
  static const language = '/language';
  static const roleSelection = '/role';
  static const phoneEntry = '/phone';
  static const workerHome = '/worker/home';
  static const swipeJobFeed = '/worker/feed';
  static const jobDetails = '/worker/job-details';
  static const workerProfileSetup = '/worker/profile-setup';

  // Member 2 (Saif): 09–16 (route stubs pending Saif's mockups)
  static const workerRequests = '/worker/requests';
  static const receivedHiringRequests = '/worker/hiring-requests';
  static const activeWork = '/worker/active-work';
  static const workProgress = '/worker/work-progress';
  static const customerHome = '/customer/home';
  static const selectCategory = '/customer/select-category';
  static const postJob = '/customer/post-job';
  static const jobPreview = '/customer/job-preview';

  // Member 3 (Ali): 17–22
  static const interestedWorkers = '/customer/interested-workers';
  static const workerProfileDetails = '/customer/worker-profile';
  static const sendSelectionRequest = '/customer/send-request';
  static const myJobs = '/customer/my-jobs';
  static const chatNotifications = '/shared/chat-notifications';
  static const profileSettings = '/shared/profile-settings';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) {
        switch (settings.name) {
          // Hamna (01–08)
          case splash:
            return const SplashScreen();
          case language:
            return const LanguageSelectionScreen();
          case roleSelection:
            return const RoleSelectionScreen();
          case phoneEntry:
            return const PhoneEntryScreen();
          case workerHome:
            return const WorkerHomeScreen();
          case swipeJobFeed:
            return const SwipeJobFeedScreen();
          case jobDetails:
            return JobDetailsScreen(job: settings.arguments as ServiceJob?);
          case workerProfileSetup:
            return const WorkerProfileSetupScreen();

          // Saif (09–16) — clean stubs until designs arrive
          case workerRequests:
            return const PendingMemberScreen(screenNumber: 9, screenTitle: 'My Requests');
          case receivedHiringRequests:
            return const PendingMemberScreen(screenNumber: 10, screenTitle: 'Received Hiring Requests');
          case activeWork:
            return const PendingMemberScreen(screenNumber: 11, screenTitle: 'My Active Work');
          case workProgress:
            return const PendingMemberScreen(screenNumber: 12, screenTitle: 'Work Progress / Completion');
          case customerHome:
            return const PendingMemberScreen(screenNumber: 13, screenTitle: 'Customer Home');
          case selectCategory:
            return const PendingMemberScreen(screenNumber: 14, screenTitle: 'Select Service Category');
          case postJob:
            return const PendingMemberScreen(screenNumber: 15, screenTitle: 'Post a Job');
          case jobPreview:
            return const PendingMemberScreen(screenNumber: 16, screenTitle: 'Job Preview & Confirmation');

          // Ali (17–22)
          case interestedWorkers:
            return InterestedWorkersScreen(job: settings.arguments as ServiceJob?);
          case workerProfileDetails:
            final args = settings.arguments as (WorkerProfile, ServiceJob?)?;
            return WorkerProfileDetailsScreen(worker: args?.$1, job: args?.$2);
          case sendSelectionRequest:
            final args = settings.arguments as (WorkerProfile, ServiceJob?)?;
            return SendSelectionRequestScreen(worker: args?.$1, job: args?.$2);
          case myJobs:
            return const MyJobsScreen();
          case chatNotifications:
            return const ChatNotificationsScreen();
          case profileSettings:
            return const ProfileSettingsScreen();

          default:
            return const SplashScreen();
        }
      },
    );
  }
}
