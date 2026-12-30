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
import 'package:sensonova_mobile/presentation/screens/profile/edit_profile_screen.dart';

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
      home: const EditProfileScreen(),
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
  group('EditProfileScreen', () {
    late InMemoryTokenStorage storage;
    late FakeAuthRepository repository;

    setUp(() {
      storage = InMemoryTokenStorage();
      repository = FakeAuthRepository(storage: storage);
    });

    testWidgets('renders form with current values', (tester) async {
      _setLargeScreen(tester);

      await tester.pumpWidget(_buildApp(
        repository: repository,
        initialAuthState: Authenticated(_sampleUser()),
      ));
      await tester.pumpAndSettle();

      final l10n = AppLocalizationsEn();
      expect(find.text(l10n.profile_editTitle), findsOneWidget);
      expect(find.text('Test'), findsOneWidget);
      expect(find.text('User'), findsOneWidget);
      expect(find.text('+905551234567'), findsOneWidget);
    });

    testWidgets('saves updated profile', (tester) async {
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

      await tester.enterText(find.byType(TextFormField).at(0), 'Jane');
      await tester.enterText(find.byType(TextFormField).at(1), 'Doe');
      await tester.enterText(find.byType(TextFormField).at(2), '+905559999999');

      expect(find.text('Jane'), findsOneWidget);
      expect(find.text('Doe'), findsOneWidget);

      await tester.tap(find.text(l10n.common_save));
      await tester.pumpAndSettle();

      final saved = await repository.getCurrentUser();
      expect(saved?.fullName, 'Jane Doe');
      expect(saved?.phone, '+905559999999');
    });
  });
}
