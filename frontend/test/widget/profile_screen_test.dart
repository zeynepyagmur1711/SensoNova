import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:sensonova_mobile/core/l10n/app_localizations.dart';
import 'package:sensonova_mobile/core/l10n/app_localizations_en.dart';
import 'package:sensonova_mobile/data/auth/fake_auth_repository.dart';
import 'package:sensonova_mobile/domain/entities/notification_prefs.dart';
import 'package:sensonova_mobile/domain/entities/user_profile.dart';
import 'package:sensonova_mobile/domain/entities/user_role.dart';
import 'package:sensonova_mobile/domain/repositories/i_auth_repository.dart';
import 'package:sensonova_mobile/presentation/providers/auth_provider.dart';
import 'package:sensonova_mobile/presentation/providers/ble_provider.dart';
import 'package:sensonova_mobile/presentation/screens/profile/profile_screen.dart';
import 'package:sensonova_mobile/domain/repositories/i_ble_repository.dart';

import '../mocks/in_memory_token_storage.dart';

void _setLargeScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
}

GoRouter _testRouter({required Widget home}) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (_, __) => home),
      GoRoute(
        path: '/profile/edit',
        builder: (_, __) => const Scaffold(body: Text('Edit')),
      ),
      GoRoute(
        path: '/notifications',
        builder: (_, __) => const Scaffold(body: Text('Notifications')),
      ),
      GoRoute(
        path: '/settings',
        builder: (_, __) => const Scaffold(body: Text('Settings')),
      ),
    ],
  );
}

Widget _buildApp({required IAuthRepository repository}) {
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(repository),
      bleConnectionStateProvider.overrideWith(
        (ref) => Stream.value(BleConnectionState.active),
      ),
    ],
    child: MaterialApp.router(
      routerConfig: _testRouter(home: const ProfileScreen()),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

UserProfile _sampleUser() => UserProfile(
      id: 'user-001',
      email: 'test@example.com',
      fullName: 'Test User',
      phone: '+905551234567',
      role: UserRole.patient,
      notificationPrefs: const NotificationPrefs(),
      createdAt: DateTime(2024, 1, 1),
    );

void main() {
  group('ProfileScreen', () {
    late InMemoryTokenStorage storage;
    late FakeAuthRepository repository;

    setUp(() {
      storage = InMemoryTokenStorage();
      repository = FakeAuthRepository(storage: storage);
    });

    testWidgets('renders profile title and user info', (tester) async {
      _setLargeScreen(tester);
      await storage.writeProfile(_sampleUser().toJson());
      await storage.writeTokenExpiresAt(
        DateTime.now().add(const Duration(hours: 1)),
      );

      await tester.pumpWidget(_buildApp(repository: repository));
      await tester.pumpAndSettle();

      final l10n = AppLocalizationsEn();
      expect(find.text(l10n.profile_viewTitle), findsOneWidget);
      expect(find.text('Test User'), findsOneWidget);
      expect(find.text(l10n.profile_caregiverAccess), findsOneWidget);
    });

    testWidgets('navigates to edit profile from user card', (tester) async {
      _setLargeScreen(tester);
      await storage.writeProfile(_sampleUser().toJson());
      await storage.writeTokenExpiresAt(
        DateTime.now().add(const Duration(hours: 1)),
      );

      await tester.pumpWidget(_buildApp(repository: repository));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Test User'));
      await tester.pumpAndSettle();

      expect(find.text('Edit'), findsOneWidget);
    });

    testWidgets('navigates to notifications', (tester) async {
      _setLargeScreen(tester);
      await storage.writeProfile(_sampleUser().toJson());
      await storage.writeTokenExpiresAt(
        DateTime.now().add(const Duration(hours: 1)),
      );

      await tester.pumpWidget(_buildApp(repository: repository));
      await tester.pumpAndSettle();

      final l10n = AppLocalizationsEn();
      await tester.tap(find.text(l10n.profile_notifications));
      await tester.pumpAndSettle();

      expect(find.text('Notifications'), findsOneWidget);
    });

    testWidgets('navigates to settings', (tester) async {
      _setLargeScreen(tester);
      await storage.writeProfile(_sampleUser().toJson());
      await storage.writeTokenExpiresAt(
        DateTime.now().add(const Duration(hours: 1)),
      );

      await tester.pumpWidget(_buildApp(repository: repository));
      await tester.pumpAndSettle();

      final l10n = AppLocalizationsEn();
      await tester.tap(find.text(l10n.settings_title));
      await tester.pumpAndSettle();

      expect(find.text('Settings'), findsOneWidget);
    });
  });
}


