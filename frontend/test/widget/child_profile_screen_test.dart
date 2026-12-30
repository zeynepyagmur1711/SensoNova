import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sensonova_mobile/core/l10n/app_localizations.dart';
import 'package:sensonova_mobile/core/l10n/app_localizations_en.dart';
import 'package:sensonova_mobile/data/auth/fake_auth_repository.dart';
import 'package:sensonova_mobile/domain/entities/child_profile.dart';
import 'package:sensonova_mobile/domain/entities/notification_prefs.dart';
import 'package:sensonova_mobile/domain/entities/user_profile.dart';
import 'package:sensonova_mobile/domain/entities/user_role.dart';
import 'package:sensonova_mobile/domain/repositories/i_auth_repository.dart';
import 'package:sensonova_mobile/presentation/providers/auth_provider.dart';
import 'package:sensonova_mobile/presentation/screens/profile/child_profile_screen.dart';

import '../mocks/in_memory_token_storage.dart';

class _ImmediateAuthNotifier extends AuthNotifier {
  _ImmediateAuthNotifier(this._state);
  final AuthState _state;

  @override
  Future<AuthState> build() async => _state;
}

const _childProfile = ChildProfile(name: 'Ali', notes: 'Notlar');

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
      childProfileProvider.overrideWith((ref) async => _childProfile),
      if (initialAuthState != null)
        authProvider.overrideWith(() => _ImmediateAuthNotifier(initialAuthState)),
    ],
    child: MaterialApp(
      home: const ChildProfileScreen(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

UserProfile _sampleUser() => UserProfile(
      id: 'user-001',
      email: 'test@example.com',
      fullName: 'Test User',
      role: UserRole.caregiver,
      notificationPrefs: const NotificationPrefs(),
      createdAt: DateTime(2024, 1, 1),
    );

void main() {
  group('ChildProfileScreen', () {
    late InMemoryTokenStorage storage;
    late FakeAuthRepository repository;

    setUp(() {
      storage = InMemoryTokenStorage();
      repository = FakeAuthRepository(storage: storage);
    });

    testWidgets('renders form with existing child data', (tester) async {
      _setLargeScreen(tester);

      await tester.pumpWidget(_buildApp(
        repository: repository,
        initialAuthState: Authenticated(_sampleUser()),
      ));
      await tester.pumpAndSettle();

      final l10n = AppLocalizationsEn();
      expect(find.text(l10n.profile_childTitle), findsOneWidget);
      expect(find.text('Ali'), findsOneWidget);
      expect(find.text('Notlar'), findsOneWidget);
    });

    testWidgets('saves child profile', (tester) async {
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

      await tester.enterText(find.byType(TextFormField).first, 'Ece');
      await tester.enterText(find.byType(TextFormField).last, 'Not');

      await tester.tap(find.text(l10n.common_save));
      await tester.pumpAndSettle();

      final saved = await repository.getChildProfile();
      expect(saved?.name, 'Ece');
      expect(saved?.notes, 'Not');
    });
  });
}
