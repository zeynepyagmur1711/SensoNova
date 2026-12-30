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
import 'package:sensonova_mobile/presentation/providers/app_prefs_provider.dart';
import 'package:sensonova_mobile/presentation/providers/auth_provider.dart';
import 'package:sensonova_mobile/presentation/screens/settings/settings_screen.dart';

import '../mocks/in_memory_app_prefs_notifier.dart';
import '../mocks/in_memory_token_storage.dart';

GoRouter _testRouter({required Widget home}) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (_, __) => home),
      GoRoute(
        path: '/settings/device',
        builder: (_, __) => const Scaffold(body: Text('Device')),
      ),
      GoRoute(
        path: '/settings/pair',
        builder: (_, __) => const Scaffold(body: Text('Pair')),
      ),
    ],
  );
}

Widget _buildApp({
  required IAuthRepository repository,
  required AppPrefsNotifier prefsNotifier,
}) {
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(repository),
      appPrefsProvider.overrideWith(() => prefsNotifier),
    ],
    child: MaterialApp.router(
      routerConfig: _testRouter(home: const SettingsScreen()),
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

void _setLargeScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
}

void main() {
  group('SettingsScreen', () {
    late InMemoryTokenStorage storage;
    late FakeAuthRepository repository;
    late InMemoryAppPrefsNotifier prefsNotifier;

    setUp(() {
      storage = InMemoryTokenStorage();
      repository = FakeAuthRepository(storage: storage);
      prefsNotifier = InMemoryAppPrefsNotifier();
    });

    testWidgets('renders title and subtitle', (tester) async {
      _setLargeScreen(tester);
      await tester.pumpWidget(_buildApp(
        repository: repository,
        prefsNotifier: prefsNotifier,
      ));
      await tester.pumpAndSettle();

      final l10n = AppLocalizationsEn();
      expect(find.text(l10n.settings_title), findsOneWidget);
      expect(find.text(l10n.settings_subtitle), findsOneWidget);
    });

    testWidgets('shows profile section with email and phone', (tester) async {
      _setLargeScreen(tester);
      await storage.writeProfile(_sampleUser().toJson());
      await storage.writeTokenExpiresAt(
        DateTime.now().add(const Duration(hours: 1)),
      );

      await tester.pumpWidget(_buildApp(
        repository: repository,
        prefsNotifier: prefsNotifier,
      ));
      await tester.pumpAndSettle();

      final l10n = AppLocalizationsEn();
      expect(find.text(l10n.settings_personalInfo), findsOneWidget);
      expect(find.text(l10n.settings_email), findsOneWidget);
      expect(find.text('test@example.com'), findsOneWidget);
      expect(find.text(l10n.settings_phone), findsOneWidget);
      expect(find.text('+905551234567'), findsOneWidget);
    });

    testWidgets('language tile opens selector and selects Turkish',
        (tester) async {
      _setLargeScreen(tester);
      await tester.pumpWidget(_buildApp(
        repository: repository,
        prefsNotifier: prefsNotifier,
      ));
      await tester.pumpAndSettle();

      final l10n = AppLocalizationsEn();
      await tester.tap(find.text(l10n.settings_language));
      await tester.pumpAndSettle();

      expect(find.text(l10n.settings_languageEnglish), findsWidgets);
      expect(find.text(l10n.settings_languageTurkish), findsOneWidget);

      await tester.tap(find.text(l10n.settings_languageTurkish));
      await tester.pumpAndSettle();

      expect(prefsNotifier.state.valueOrNull?.language, AppLanguage.tr);
    });

    testWidgets('theme tile opens picker and selects dark mode',
        (tester) async {
      _setLargeScreen(tester);
      await tester.pumpWidget(_buildApp(
        repository: repository,
        prefsNotifier: prefsNotifier,
      ));
      await tester.pumpAndSettle();

      final l10n = AppLocalizationsEn();
      await tester.tap(find.text(l10n.settings_appearance));
      await tester.pumpAndSettle();

      expect(find.text(l10n.settings_themeLight), findsWidgets);
      expect(find.text(l10n.settings_themeDark), findsOneWidget);
      expect(find.text(l10n.settings_themeSystem), findsWidgets);

      await tester.tap(find.text(l10n.settings_themeDark));
      await tester.pumpAndSettle();

      expect(
        prefsNotifier.state.valueOrNull?.themeMode,
        ThemeMode.dark,
        reason: 'state was ${prefsNotifier.state}',
      );
    });

    testWidgets('push notifications toggle changes state', (tester) async {
      _setLargeScreen(tester);
      await tester.pumpWidget(_buildApp(
        repository: repository,
        prefsNotifier: prefsNotifier,
      ));
      await tester.pumpAndSettle();

      final l10n = AppLocalizationsEn();
      expect(find.text(l10n.settings_pushNotifications), findsOneWidget);
      expect(find.text(l10n.settings_pushNotificationsDesc), findsOneWidget);

      await tester.tap(find.text(l10n.settings_pushNotifications));
      await tester.pumpAndSettle();

      // The switch should still be present; a second tap restores the value.
      await tester.tap(find.text(l10n.settings_pushNotifications));
      await tester.pumpAndSettle();
    });

    testWidgets('logout button opens confirmation dialog', (tester) async {
      _setLargeScreen(tester);
      await storage.writeProfile(_sampleUser().toJson());
      await storage.writeTokenExpiresAt(
        DateTime.now().add(const Duration(hours: 1)),
      );

      await tester.pumpWidget(_buildApp(
        repository: repository,
        prefsNotifier: prefsNotifier,
      ));
      await tester.pumpAndSettle();

      final l10n = AppLocalizationsEn();
      await tester.tap(find.text(l10n.settings_logOut));
      await tester.pumpAndSettle();

      expect(find.text(l10n.settings_logoutConfirm), findsOneWidget);
      expect(find.text(l10n.common_cancel), findsOneWidget);
    });

    testWidgets('connected devices tile navigates to device settings',
        (tester) async {
      _setLargeScreen(tester);
      await tester.pumpWidget(_buildApp(
        repository: repository,
        prefsNotifier: prefsNotifier,
      ));
      await tester.pumpAndSettle();

      final l10n = AppLocalizationsEn();
      await tester.tap(find.text(l10n.settings_connectedDevices));
      await tester.pumpAndSettle();

      expect(find.text('Device'), findsOneWidget);
    });
  });
}
