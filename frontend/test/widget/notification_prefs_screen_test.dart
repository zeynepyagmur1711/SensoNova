import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sensonova_mobile/core/l10n/app_localizations.dart';
import 'package:sensonova_mobile/core/l10n/app_localizations_en.dart';
import 'package:sensonova_mobile/data/auth/fake_auth_repository.dart';
import 'package:sensonova_mobile/domain/entities/notification_prefs.dart';
import 'package:sensonova_mobile/domain/entities/user_profile.dart';
import 'package:sensonova_mobile/domain/entities/user_role.dart';
import 'package:sensonova_mobile/domain/repositories/i_auth_repository.dart';
import 'package:sensonova_mobile/presentation/providers/auth_provider.dart';
import 'package:sensonova_mobile/presentation/screens/profile/notification_prefs_screen.dart';

import '../mocks/in_memory_token_storage.dart';

class _ImmediateAuthNotifier extends AuthNotifier {
  _ImmediateAuthNotifier(this._state);
  final AuthState _state;

  @override
  Future<AuthState> build() async => _state;
}

void _setLargeScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
}

Widget _buildApp({
  required IAuthRepository repository,
  AuthState? initialAuthState,
}) {
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(repository),
      if (initialAuthState != null)
        authProvider.overrideWith(() => _ImmediateAuthNotifier(initialAuthState)),
    ],
    child: MaterialApp(
      home: const NotificationPrefsScreen(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

UserProfile _sampleUser() => UserProfile(
      id: 'user-001',
      email: 'test@example.com',
      fullName: 'Test User',
      role: UserRole.patient,
      notificationPrefs: const NotificationPrefs(email: true, push: true, alerts: true),
      createdAt: DateTime(2024, 1, 1),
    );

void main() {
  group('NotificationPrefsScreen', () {
    late InMemoryTokenStorage storage;
    late FakeAuthRepository repository;

    setUp(() {
      storage = InMemoryTokenStorage();
      repository = FakeAuthRepository(storage: storage);
    });

    testWidgets('renders toggles and saves preferences', (tester) async {
      _setLargeScreen(tester);
      await storage.writeProfile(_sampleUser().toJson());
      await storage.writeTokenExpiresAt(
        DateTime.now().add(const Duration(hours: 1)),
      );

      await tester.pumpWidget(_buildApp(
        repository: repository,
        initialAuthState: Authenticated(_sampleUser()),
      ));
      await tester.pumpAndSettle();

      final l10n = AppLocalizationsEn();
      expect(find.text(l10n.profile_emailNotifications), findsOneWidget);
      expect(find.text(l10n.profile_pushNotifications), findsOneWidget);
      expect(find.text(l10n.profile_alertNotifications), findsOneWidget);

      // Disable all toggles.
      final switches = find.byType(Switch);
      for (var i = 0; i < 3; i++) {
        await tester.tap(switches.at(i));
        await tester.pump();
      }

      await tester.tap(find.text(l10n.common_save));
      await tester.pumpAndSettle();

      final saved = await repository.getCurrentUser();
      expect(saved?.notificationPrefs.email, isFalse);
      expect(saved?.notificationPrefs.push, isFalse);
      expect(saved?.notificationPrefs.alerts, isFalse);
    });
  });
}
