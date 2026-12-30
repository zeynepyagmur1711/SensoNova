import 'package:flutter_test/flutter_test.dart';
import 'package:sensonova_mobile/data/auth/fake_auth_repository.dart';
import 'package:sensonova_mobile/domain/entities/child_profile.dart';
import 'package:sensonova_mobile/domain/entities/notification_prefs.dart';
import 'package:sensonova_mobile/domain/entities/user_role.dart';
import 'package:sensonova_mobile/domain/repositories/i_auth_repository.dart';

import '../mocks/in_memory_token_storage.dart';

void main() {
  group('FakeAuthRepository', () {
    late InMemoryTokenStorage storage;
    late FakeAuthRepository repo;

    setUp(() {
      storage = InMemoryTokenStorage();
      repo = FakeAuthRepository(storage: storage);
    });

    group('login', () {
      test('returns user on valid patient credentials', () async {
        final result =
            await repo.login('test@patient.com', 'Test123!');
        expect(result, isA<AuthSuccess>());
        final user = (result as AuthSuccess).user;
        expect(user.role, UserRole.patient);
        expect(user.email, 'test@patient.com');
        expect(await repo.isAuthenticated(), isTrue);
      });

      test('returns user on valid caregiver credentials', () async {
        final result =
            await repo.login('test@caregiver.com', 'Test123!');
        expect(result, isA<AuthSuccess>());
        expect((result as AuthSuccess).user.role, UserRole.caregiver);
      });

      test('returns user on valid therapist credentials', () async {
        final result =
            await repo.login('test@therapist.com', 'Test123!');
        expect(result, isA<AuthSuccess>());
        expect((result as AuthSuccess).user.role, UserRole.therapist);
      });

      test('returns invalid_credentials on wrong password', () async {
        final result = await repo.login('test@patient.com', 'Wrong');
        expect(result, isA<AuthFailure>());
        expect((result as AuthFailure).code, 'auth_error_invalid_credentials');
      });

      test('returns invalid_credentials on unknown email', () async {
        final result = await repo.login('unknown@test.com', 'Test123!');
        expect(result, isA<AuthFailure>());
        expect((result as AuthFailure).code, 'auth_error_invalid_credentials');
      });

      test('returns account_locked for locked user', () async {
        final result = await repo.login('locked@example.com', 'Test123!');
        expect(result, isA<AuthFailure>());
        expect((result as AuthFailure).code, 'auth_error_account_locked');
      });
    });

    group('register', () {
      test('creates a new patient account', () async {
        final result = await repo.register(
          'new@patient.com',
          'Test123!',
          UserRole.patient,
        );
        expect(result, isA<AuthSuccess>());
        final user = (result as AuthSuccess).user;
        expect(user.email, 'new@patient.com');
        expect(user.role, UserRole.patient);
      });

      test('persists new account across repository instances', () async {
        await repo.register('persist@test.com', 'Test123!', UserRole.patient);
        final repo2 = FakeAuthRepository(storage: storage);
        final result = await repo2.login('persist@test.com', 'Test123!');
        expect(result, isA<AuthSuccess>());
      });

      test('rejects duplicate email', () async {
        await repo.register('dup@test.com', 'Test123!', UserRole.patient);
        final result =
            await repo.register('dup@test.com', 'Test123!', UserRole.patient);
        expect(result, isA<AuthFailure>());
        expect((result as AuthFailure).code, 'auth_error_email_in_use');
      });

      test('rejects weak password', () async {
        final result =
            await repo.register('weak@test.com', '123', UserRole.patient);
        expect(result, isA<AuthFailure>());
        expect((result as AuthFailure).code, 'auth_error_weak_password');
      });

      test('rejects invalid email', () async {
        final result =
            await repo.register('not-an-email', 'Test123!', UserRole.patient);
        expect(result, isA<AuthFailure>());
        expect((result as AuthFailure).code, 'auth_error_invalid_email');
      });
    });

    group('logout', () {
      test('clears session', () async {
        await repo.login('test@patient.com', 'Test123!');
        expect(await repo.isAuthenticated(), isTrue);
        await repo.logout();
        expect(await repo.isAuthenticated(), isFalse);
        expect(await repo.getCurrentUser(), isNull);
      });
    });

    group('profile', () {
      test('saves profile and updates current user', () async {
        await repo.login('test@patient.com', 'Test123!');
        final updated = await repo.saveProfile(
          fullName: 'John Doe',
          phone: '+1234567890',
          notificationPrefs: const NotificationPrefs(
            email: false,
            push: true,
            alerts: false,
          ),
        );
        expect(updated.fullName, 'John Doe');
        expect(updated.phone, '+1234567890');

        final current = await repo.getCurrentUser();
        expect(current?.fullName, 'John Doe');
      });
    });

    group('child profile', () {
      test('saves and retrieves caregiver child profile', () async {
        await repo.login('test@caregiver.com', 'Test123!');
        final child = const ChildProfile(name: 'Alice');
        final saved = await repo.saveChildProfile(child);
        expect(saved.name, 'Alice');

        final retrieved = await repo.getChildProfile();
        expect(retrieved?.name, 'Alice');
      });
    });

    group('refreshToken', () {
      test('refreshes active session', () async {
        await repo.login('test@patient.com', 'Test123!');
        final firstExpiry = await storage.readTokenExpiresAt();
        await Future.delayed(const Duration(milliseconds: 10));
        final result = await repo.refreshToken();
        expect(result, isA<AuthSuccess>());
        final secondExpiry = await storage.readTokenExpiresAt();
        expect(secondExpiry!.isAfter(firstExpiry!), isTrue);
      });

      test('returns session_expired when no session exists', () async {
        final result = await repo.refreshToken();
        expect(result, isA<AuthFailure>());
        expect((result as AuthFailure).code, 'auth_error_session_expired');
      });
    });
  });
}
