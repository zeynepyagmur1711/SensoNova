import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'presentation/screens/onboarding/splash_screen.dart';
import 'presentation/screens/onboarding/language_selection_screen.dart';
import 'presentation/screens/onboarding/onboarding_flow_screen.dart';
import 'presentation/screens/onboarding/auth_screen.dart';
import 'presentation/screens/onboarding/profile_setup_screen.dart';
import 'presentation/screens/dashboard/clinical_dashboard_screen.dart';
import 'presentation/screens/intervention/manual_support_screen.dart';
import 'presentation/screens/safety/safety_support_screen.dart';
import 'presentation/screens/history/intervention_history_screen.dart';
import 'presentation/screens/history/event_detail_screen.dart';
import 'presentation/screens/history/progress_tracking_screen.dart';
import 'presentation/screens/settings/settings_screen.dart';
import 'presentation/screens/settings/device_settings_screen.dart';
import 'presentation/screens/settings/device_pairing_screen.dart';
import 'presentation/screens/baseline/baseline_collection_screen.dart';
import 'presentation/screens/live/live_status_screen.dart';
import 'presentation/screens/sensors/sensor_monitoring_screen.dart';
import 'presentation/screens/communication/notifications_screen.dart';
import 'presentation/screens/communication/messages_list_screen.dart';
import 'presentation/screens/communication/conversation_screen.dart';
import 'presentation/screens/appointments/appointments_screen.dart';
import 'presentation/screens/profile/profile_screen.dart';
import 'presentation/screens/profile/edit_profile_screen.dart';
import 'presentation/screens/profile/child_profile_screen.dart';
import 'presentation/screens/profile/notification_prefs_screen.dart';
import 'presentation/providers/app_prefs_provider.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/widgets/bottom_nav.dart';
import 'domain/entities/intervention_event.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = _RouterRefreshNotifier(ref);
  ref.onDispose(notifier.dispose);

  final router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: notifier,
    redirect: (context, state) => _authGuard(ref, state),
    routes: [
      GoRoute(
          path: '/splash',
          name: 'splash',
          builder: (ctx, _) => const SplashScreen()),
      GoRoute(
          path: '/language-select',
          name: 'languageSelect',
          builder: (ctx, _) => const LanguageSelectionScreen()),
      GoRoute(
          path: '/onboarding',
          name: 'onboarding',
          builder: (ctx, _) => const OnboardingFlowScreen()),
      GoRoute(
          path: '/auth',
          name: 'auth',
          builder: (ctx, _) => const AuthScreen()),
      GoRoute(
          path: '/profile-setup',
          name: 'profileSetup',
          builder: (ctx, _) => const ProfileSetupScreen()),
      ShellRoute(
        builder: (ctx, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
              path: '/dashboard',
              name: 'dashboard',
              builder: (ctx, _) => const ClinicalDashboardScreen()),
          GoRoute(
              path: '/history',
              name: 'history',
              builder: (ctx, _) => const InterventionHistoryScreen(),
              routes: [
                GoRoute(
                  path: 'detail',
                  name: 'eventDetail',
                  builder: (ctx, state) {
                    final event = state.extra as InterventionEvent;
                    return EventDetailScreen(event: event);
                  },
                ),
              ]),
          GoRoute(
              path: '/profile',
              name: 'profile',
              builder: (ctx, _) => const ProfileScreen(),
              routes: [
                GoRoute(
                  path: 'edit',
                  name: 'editProfile',
                  builder: (ctx, _) => const EditProfileScreen(),
                ),
                GoRoute(
                  path: 'child',
                  name: 'childProfile',
                  builder: (ctx, _) => const ChildProfileScreen(),
                ),
                GoRoute(
                  path: 'notifications',
                  name: 'notificationPrefs',
                  builder: (ctx, _) => const NotificationPrefsScreen(),
                ),
              ]),
        ],
      ),
      GoRoute(
          path: '/notifications',
          name: 'notifications',
          builder: (ctx, _) => const NotificationsScreen()),
      GoRoute(
          path: '/messages',
          name: 'messages',
          builder: (ctx, _) => const MessagesListScreen(),
          routes: [
            GoRoute(
              path: ':threadId',
              name: 'conversation',
              builder: (ctx, state) {
                final threadId = state.pathParameters['threadId']!;
                return ConversationScreen(threadId: threadId);
              },
            ),
          ]),
      GoRoute(
          path: '/appointments',
          name: 'appointments',
          builder: (ctx, _) => const AppointmentsScreen()),
      GoRoute(
          path: '/support',
          name: 'support',
          builder: (ctx, _) => const ManualSupportScreen()),
      GoRoute(
          path: '/safety',
          name: 'safety',
          builder: (ctx, _) => const SafetySupportScreen()),
      GoRoute(
          path: '/progress',
          name: 'progress',
          builder: (ctx, _) => const ProgressTrackingScreen()),
      GoRoute(
          path: '/settings',
          name: 'settings',
          builder: (ctx, _) => const SettingsScreen(),
          routes: [
            GoRoute(
              path: 'device',
              name: 'deviceSettings',
              builder: (ctx, _) => const DeviceSettingsScreen(),
            ),
            GoRoute(
              path: 'pair',
              name: 'devicePairing',
              builder: (ctx, _) => const DevicePairingScreen(),
            ),
          ]),
      GoRoute(
          path: '/baseline',
          name: 'baseline',
          builder: (ctx, _) => const BaselineCollectionScreen()),
      GoRoute(
          path: '/live',
          name: 'live',
          builder: (ctx, _) => const LiveStatusScreen()),
      GoRoute(
          path: '/sensors',
          name: 'sensors',
          builder: (ctx, _) => const SensorMonitoringScreen()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

/// Redirect guard — evaluated after every navigation event.
///
/// Priority:
///   1. No language selected → /language-select
///   2. Onboarding not done → /onboarding
///   3. Not authenticated → /auth
///   4. Profile not completed → /profile-setup
///   5. Setup complete — prevent back-navigation to setup screens.
String? _authGuard(Ref ref, GoRouterState state) {
  final loc = state.matchedLocation;

  // Splash manages its own transition; don't intercept it.
  if (loc == '/splash') return null;

  final prefs = ref.read(appPrefsProvider).valueOrNull;
  final authState = ref.read(authProvider).valueOrNull;

  // Prefs or auth state still loading — hold position (splash is still visible).
  if (prefs == null || authState == null) return null;

  if (prefs.language == null) {
    return loc == '/language-select' ? null : '/language-select';
  }
  if (!prefs.onboardingCompleted) {
    return loc == '/onboarding' ? null : '/onboarding';
  }

  final isAuthenticated = authState is Authenticated;
  final hasProfile = prefs.profileCompleted ||
      (isAuthenticated && authState.user.fullName.isNotEmpty);

  if (!isAuthenticated) {
    return loc == '/auth' ? null : '/auth';
  }

  if (!hasProfile) {
    return loc == '/profile-setup' ? null : '/profile-setup';
  }

  if (!prefs.baselineCompleted) {
    return loc == '/baseline' ? null : '/baseline';
  }

  // Setup complete — prevent back-navigation to setup screens.
  final setupLocations = {
    '/language-select',
    '/onboarding',
    '/auth',
    '/profile-setup',
    '/baseline',
  };
  if (setupLocations.contains(loc)) return '/dashboard';

  return null;
}

class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    ref.listen(appPrefsProvider, (_, __) => notifyListeners());
    ref.listen(authProvider, (_, __) => notifyListeners());
  }
}


