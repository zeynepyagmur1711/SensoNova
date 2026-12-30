import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sensonova_mobile/data/auth/fake_auth_repository.dart';
import 'package:sensonova_mobile/domain/entities/notification_prefs.dart';
import 'package:sensonova_mobile/domain/entities/user_role.dart';
import 'package:sensonova_mobile/presentation/providers/auth_provider.dart';

import '../mocks/in_memory_token_storage.dart';

void main() {
  group('AuthNotifier', () {
    late InMemoryTokenStorage storage;
    late FakeAuthRepository repo;

    setUp(() {
      storage = InMemoryTokenStorage();
      repo = FakeAuthRepository(storage: storage);
    });

    ProviderContainer createContainer() {
      return ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(repo),
        ],
      );
    }

    test('build returns Authenticated when session exists', () async {
      await repo.login('test@patient.com', 'Test123!');
      await repo.saveProfile(
        fullName: 'John Doe',
        notificationPrefs: const NotificationPrefs(),
      );
      final container = createContainer();
      addTearDown(container.dispose);

      final state = await container.read(authProvider.future);
      expect(state, isA<Authenticated>());
      expect((state as Authenticated).user.fullName, 'John Doe');
    });

    test('build returns AuthInitial when no session', () async {
      final container = createContainer();
      addTearDown(container.dispose);

      final state = await container.read(authProvider.future);
      expect(state, isA<AuthInitial>());
    });

    test('login transitions to Authenticated on success', () async {
      final container = createContainer();
      addTearDown(container.dispose);

      await container
          .read(authProvider.notifier)
          .login('test@patient.com', 'Test123!');

      final state = container.read(authProvider).valueOrNull;
      expect(state, isA<Authenticated>());
      expect((state as Authenticated).user.role, UserRole.patient);
    });

    test('login transitions to AuthError on failure', () async {
      final container = createContainer();
      addTearDown(container.dispose);

      await container
          .read(authProvider.notifier)
          .login('test@patient.com', 'Wrong');

      final state = container.read(authProvider).valueOrNull;
      expect(state, isA<AuthError>());
      expect((state as AuthError).code, 'auth_error_invalid_credentials');
    });

    test('register transitions to Authenticated on success', () async {
      final container = createContainer();
      addTearDown(container.dispose);

      await container
          .read(authProvider.notifier)
          .register('new@test.com', 'Test123!', UserRole.caregiver);

      final state = container.read(authProvider).valueOrNull;
      expect(state, isA<Authenticated>());
      expect((state as Authenticated).user.role, UserRole.caregiver);
    });

    test('logout transitions to AuthInitial', () async {
      final container = createContainer();
      addTearDown(container.dispose);

      await container
          .read(authProvider.notifier)
          .login('test@patient.com', 'Test123!');
      await container.read(authProvider.notifier).logout();

      final state = container.read(authProvider).valueOrNull;
      expect(state, isA<AuthInitial>());
    });

    test('saveProfile updates Authenticated state', () async {
      final container = createContainer();
      addTearDown(container.dispose);

      await container
          .read(authProvider.notifier)
          .login('test@patient.com', 'Test123!');
      await container.read(authProvider.notifier).saveProfile(
            fullName: 'Jane Doe',
            notificationPrefs: const NotificationPrefs(),
          );

      final state = container.read(authProvider).valueOrNull;
      expect(state, isA<Authenticated>());
      expect((state as Authenticated).user.fullName, 'Jane Doe');
    });
  });
}
