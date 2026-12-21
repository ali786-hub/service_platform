import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'src/core/router/app_routes.dart';
import 'src/features/customer/customer_posting_screens.dart';
import 'src/features/customer/customer_selection_screens.dart';
import 'src/features/onboarding/onboarding_screens.dart';
import 'src/features/shared/shared_screens.dart';
import 'src/features/worker/worker_discovery_screens.dart';
import 'src/features/worker/worker_workflow_screens.dart';
import 'src/models/taskly_models.dart';
import 'src/services/app_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TasklyApp());
}

class TasklyApp extends StatefulWidget {
  const TasklyApp({super.key});

  @override
  State<TasklyApp> createState() => _TasklyAppState();
}

class _TasklyAppState extends State<TasklyApp> {
  final TasklyController _controller = TasklyController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;

    Widget page;
    switch (settings.name) {
      // Member 1 (Hamna) — Screens 01–08
      case AppRoutes.splash:
        page = const SplashScreen();
        break;
      case AppRoutes.languageSelection:
        page = const LanguageSelectionScreen();
        break;
      case AppRoutes.roleSelection:
        page = const RoleSelectionScreen();
        break;
      case AppRoutes.phoneEntry:
        page = const PhoneEntryScreen();
        break;
      case AppRoutes.workerHome:
        page = const WorkerHomeScreen();
        break;
      case AppRoutes.swipeJobFeed:
        page = const SwipeJobFeedScreen();
        break;
      case AppRoutes.jobDetails:
        page = JobDetailsScreen(job: args is ServiceJob ? args : null);
        break;
      case AppRoutes.workerProfileSetup:
        page = const WorkerProfileSetupScreen();
        break;

      // Member 2 (Saif) — Screens 09–16b
      case AppRoutes.workerRequests:
        page = const WorkerRequestsScreen();
        break;
      case AppRoutes.hiringRequests:
        page = const HiringRequestsScreen();
        break;
      case AppRoutes.activeWork:
        page = const ActiveWorkScreen();
        break;
      case AppRoutes.workProgress:
        page = WorkProgressScreen(assignmentId: args is String ? args : null);
        break;
      case AppRoutes.customerHome:
        page = const CustomerHomeScreen();
        break;
      case AppRoutes.selectCategory:
        page = const SelectCategoryScreen();
        break;
      case AppRoutes.postJob:
        page = const PostJobScreen();
        break;
      case AppRoutes.jobPreview:
        page = const JobPreviewScreen();
        break;
      case AppRoutes.jobPublished:
        page = const JobPublishedScreen();
        break;

      // Member 3 (Ali) — Screens 17–22
      case AppRoutes.interestedWorkers:
        page = InterestedWorkersScreen(job: args is ServiceJob ? args : null);
        break;
      case AppRoutes.workerProfileDetails:
        page = WorkerProfileDetailsScreen(
          worker: args is WorkerProfile ? args : null,
        );
        break;
      case AppRoutes.sendSelectionRequest:
        WorkerProfile? worker;
        ServiceJob? job;
        if (args is Map<String, dynamic>) {
          if (args['worker'] is WorkerProfile) {
            worker = args['worker'] as WorkerProfile;
          }
          if (args['job'] is ServiceJob) {
            job = args['job'] as ServiceJob;
          }
        } else if (args is WorkerProfile) {
          worker = args;
        }
        page = SendSelectionRequestScreen(worker: worker, job: job);
        break;
      case AppRoutes.myJobs:
        page = const MyJobsScreen();
        break;
      case AppRoutes.chatNotifications:
        page = const ChatNotificationsScreen();
        break;
      case AppRoutes.profileSettings:
        page = const ProfileSettingsScreen();
        break;

      default:
        page = const SplashScreen();
    }

    var loaded = false;
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (context) {
        if (!loaded && _controller.isLive) {
          loaded = true;
          final Future<void> Function()? load = switch (settings.name) {
            AppRoutes.interestedWorkers when args is ServiceJob =>
              () => _controller.loadInterestedWorkers(args.id),
            AppRoutes.chatNotifications => () => _controller.refreshLive(
              includeMessages: true,
              assignmentId: args is String ? args : null,
            ),
            AppRoutes.workerRequests || AppRoutes.hiringRequests ||
            AppRoutes.activeWork || AppRoutes.swipeJobFeed ||
            AppRoutes.myJobs => _controller.refreshLive,
            _ => null,
          };
          if (load != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) TasklyScope.perform(context, load);
            });
          }
        }
        return page;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return TasklyScope(
      controller: _controller,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return MaterialApp(
            title: 'Taskly',
            debugShowCheckedModeBanner: false,
            theme: _controller.activeTheme,
            locale: _controller.isUrdu ? const Locale('ur') : const Locale('en'),
            supportedLocales: const [Locale('en'), Locale('ur')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            builder: (context, child) {
              return Directionality(
                textDirection:
                    _controller.isUrdu ? TextDirection.rtl : TextDirection.ltr,
                child: child ?? const SizedBox.shrink(),
              );
            },
            initialRoute: AppRoutes.splash,
            onGenerateRoute: _onGenerateRoute,
          );
        },
      ),
    );
  }
}
