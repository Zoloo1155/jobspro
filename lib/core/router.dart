import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/job.dart';
import '../repositories/chat_repository.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/otp_screen.dart';
import '../screens/auth/profile_setup_screen.dart';
import '../screens/auth/result_screen.dart';
import '../screens/auth/set_password_screen.dart';
import '../screens/auth/sign_in_screen.dart';
import '../screens/auth/sign_up_screen.dart';
import '../screens/auth/splash_screen.dart';
import '../screens/auth/welcome_screen.dart';
import '../screens/chat/chat_room_screen.dart';
import '../screens/chat/chats_screen.dart';
import '../screens/main_shell.dart';
import '../screens/profile/help_screen.dart';
import '../screens/profile/location_screen.dart';
import '../screens/profile/notification_settings_screen.dart';
import '../screens/profile/notifications_screen.dart';
import '../screens/profile/privacy_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/profile/profile_setting_screen.dart';
import '../screens/recruiter/add_job_screen.dart';
import '../screens/recruiter/all_jobs_screen.dart';
import '../screens/recruiter/applicant_detail_screen.dart';
import '../screens/recruiter/recruiter_dashboard_screen.dart';
import '../screens/recruiter/recruiter_job_detail_screen.dart';
import '../screens/seeker/apply_screen.dart';
import '../screens/seeker/home_screen.dart';
import '../screens/seeker/job_detail_screen.dart';
import '../screens/seeker/my_applications_screen.dart';
import '../screens/seeker/search_screen.dart';

final _rootKey = GlobalKey<NavigatorState>();
final _shellKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/splash',
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/welcome', builder: (_, __) => const WelcomeScreen()),
      GoRoute(path: '/signup', builder: (_, __) => const SignUpScreen()),
      GoRoute(path: '/signin', builder: (_, __) => const SignInScreen()),
      GoRoute(
          path: '/forgot', builder: (_, __) => const ForgotPasswordScreen()),
      GoRoute(
        path: '/otp',
        builder: (_, s) {
          final extra = s.extra as Map<String, dynamic>;
          return OtpScreen(
              email: extra['email'], recovery: extra['recovery'] ?? false);
        },
      ),
      GoRoute(
          path: '/set-password', builder: (_, __) => const SetPasswordScreen()),
      GoRoute(
          path: '/profile-setup',
          builder: (_, __) => const ProfileSetupScreen()),
      GoRoute(
          path: '/result/:kind',
          builder: (_, s) => ResultScreen.fromKind(s.pathParameters['kind']!)),

      // Bottom-nav shell: 3 tabs (the profile is opened from the avatar at the top-left)
      ShellRoute(
        navigatorKey: _shellKey,
        builder: (_, state, child) =>
            MainShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(
              path: '/home',
              pageBuilder: (_, s) => tabPage(s, const HomeScreen())),
          GoRoute(
              path: '/dashboard',
              pageBuilder: (_, s) => tabPage(s, const MyApplicationsScreen())),
          GoRoute(
              path: '/r/dashboard',
              pageBuilder: (_, s) =>
                  tabPage(s, const RecruiterDashboardScreen())),
          GoRoute(
              path: '/r/jobs',
              pageBuilder: (_, s) => tabPage(s, const AllJobsScreen())),
          GoRoute(
              path: '/chats',
              pageBuilder: (_, s) => tabPage(s, const ChatsScreen())),
        ],
      ),

      // Full-screen routes above the shell
      GoRoute(
          path: '/profile',
          parentNavigatorKey: _rootKey,
          builder: (_, __) => const ProfileScreen()),
      GoRoute(
          path: '/search',
          parentNavigatorKey: _rootKey,
          builder: (_, __) => const SearchScreen()),
      GoRoute(
          path: '/job/:id',
          parentNavigatorKey: _rootKey,
          builder: (_, s) => JobDetailScreen(jobId: s.pathParameters['id']!)),
      GoRoute(
          path: '/job/:id/apply',
          parentNavigatorKey: _rootKey,
          builder: (_, s) => ApplyScreen(jobId: s.pathParameters['id']!)),
      GoRoute(
          path: '/notifications',
          parentNavigatorKey: _rootKey,
          builder: (_, __) => const NotificationsScreen()),
      GoRoute(
        path: '/chat/:id',
        parentNavigatorKey: _rootKey,
        builder: (_, s) => ChatRoomScreen(
            conversationId: s.pathParameters['id']!,
            args: s.extra is ChatArgs ? s.extra as ChatArgs : null),
      ),
      GoRoute(
          path: '/settings/profile',
          parentNavigatorKey: _rootKey,
          builder: (_, __) => const ProfileSettingScreen()),
      GoRoute(
          path: '/settings/location',
          parentNavigatorKey: _rootKey,
          builder: (_, __) => const LocationScreen()),
      GoRoute(
          path: '/settings/notifications',
          parentNavigatorKey: _rootKey,
          builder: (_, __) => const NotificationSettingsScreen()),
      GoRoute(
          path: '/privacy',
          parentNavigatorKey: _rootKey,
          builder: (_, __) => const PrivacyScreen()),
      GoRoute(
          path: '/help',
          parentNavigatorKey: _rootKey,
          builder: (_, __) => const HelpScreen()),
      GoRoute(
          path: '/r/add-job',
          parentNavigatorKey: _rootKey,
          builder: (_, __) => const AddJobScreen()),
      GoRoute(
          path: '/r/job/:id',
          parentNavigatorKey: _rootKey,
          builder: (_, s) => RecruiterJobDetailScreen(job: s.extra as Job)),
      GoRoute(
          path: '/r/applicant',
          parentNavigatorKey: _rootKey,
          builder: (_, s) =>
              ApplicantDetailScreen(applicant: s.extra as Applicant)),
    ],
  );
});
