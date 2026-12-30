import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/auth/fake_auth_repository.dart';
import '../../data/rest/api_client.dart';
import '../../domain/entities/child_profile.dart';
import '../../domain/entities/notification_prefs.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/entities/user_role.dart';
import '../../domain/repositories/i_auth_repository.dart';
import '../../domain/usecases/login.dart';
import '../../domain/usecases/logout.dart';
import '../../domain/usecases/refresh_token.dart';
import '../../domain/usecases/register.dart';

/// Repository provider.
///
/// Switch to the real [AuthRepository] once the backend is ready.
final authRepositoryProvider = Provider<IAuthRepository>((ref) {
  return FakeAuthRepository();
});

/// Lightweight API client provider for future remote integration.
final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

final loginProvider = Provider<Login>((ref) => Login(ref.watch(authRepositoryProvider)));
final registerProvider = Provider<Register>((ref) => Register(ref.watch(authRepositoryProvider)));
final logoutProvider = Provider<Logout>((ref) => Logout(ref.watch(authRepositoryProvider)));
final refreshTokenProvider = Provider<RefreshToken>(
    (ref) => RefreshToken(ref.watch(authRepositoryProvider)));

/// Current authenticated user (null when not logged in).
final currentUserProvider = FutureProvider<UserProfile?>((ref) async {
  final repo = ref.watch(authRepositoryProvider);
  return repo.getCurrentUser();
});

/// Current child profile, if any.
final childProfileProvider = FutureProvider<ChildProfile?>((ref) async {
  final repo = ref.watch(authRepositoryProvider);
  return repo.getChildProfile();
});

sealed class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class Authenticated extends AuthState {
  const Authenticated(this.user);
  final UserProfile user;
}

class AuthError extends AuthState {
  const AuthError(this.code);
  final String code;
}

class AuthNotifier extends AsyncNotifier<AuthState> {
  Login get _login => ref.read(loginProvider);
  Register get _register => ref.read(registerProvider);
  Logout get _logout => ref.read(logoutProvider);
  RefreshToken get _refresh => ref.read(refreshTokenProvider);
  IAuthRepository get _repo => ref.read(authRepositoryProvider);

  @override
  Future<AuthState> build() async {
    final user = await _repo.getCurrentUser();
    if (user == null) return const AuthInitial();
    final isAuth = await _repo.isAuthenticated();
    if (!isAuth) {
      final result = await _refresh();
      if (result is AuthSuccess) return Authenticated(result.user);
      await _logout();
      return const AuthInitial();
    }
    return Authenticated(user);
  }

  Future<void> checkAuthStatus() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final user = await _repo.getCurrentUser();
      if (user == null) return const AuthInitial();
      final isAuth = await _repo.isAuthenticated();
      if (!isAuth) {
        final result = await _refresh();
        if (result is AuthSuccess) return Authenticated(result.user);
        await _logout();
        return const AuthInitial();
      }
      return Authenticated(user);
    });
  }

  Future<void> login(String email, String password) async {
    state = const AsyncData(AuthLoading());
    final result = await _login(email, password);
    _handleResult(result);
  }

  Future<void> register(String email, String password, UserRole role) async {
    state = const AsyncData(AuthLoading());
    final result = await _register(email, password, role);
    _handleResult(result);
  }

  Future<void> logout() async {
    state = const AsyncData(AuthLoading());
    await _logout();
    state = const AsyncData(AuthInitial());
    ref.invalidate(currentUserProvider);
    ref.invalidate(childProfileProvider);
  }

  Future<void> saveProfile({
    required String fullName,
    String? phone,
    required NotificationPrefs notificationPrefs,
    String? ageGroup,
    String? usageGoal,
    List<String>? sensoryPreferences,
  }) async {
    state = const AsyncData(AuthLoading());
    final updated = await _repo.saveProfile(
      fullName: fullName,
      phone: phone,
      notificationPrefs: notificationPrefs,
      ageGroup: ageGroup,
      usageGoal: usageGoal,
      sensoryPreferences: sensoryPreferences,
    );
    state = AsyncData(Authenticated(updated));
    ref.invalidate(currentUserProvider);
  }

  Future<void> saveChildProfile(ChildProfile child) async {
    await _repo.saveChildProfile(child);
    ref.invalidate(childProfileProvider);
  }

  void _handleResult(AuthResult result) {
    if (result is AuthSuccess) {
      state = AsyncData(Authenticated(result.user));
      ref.invalidate(currentUserProvider);
    } else if (result is AuthFailure) {
      state = AsyncData(AuthError(result.code));
    }
  }
}

final authProvider = AsyncNotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
