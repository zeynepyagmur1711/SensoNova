import '../entities/child_profile.dart';
import '../entities/notification_prefs.dart';
import '../entities/user_profile.dart';
import '../entities/user_role.dart';

/// Auth operation result.
///
/// Success carries the authenticated [UserProfile].
/// Failure carries a localized error code (caller maps to UI text).
sealed class AuthResult {
  const AuthResult();
}

class AuthSuccess extends AuthResult {
  const AuthSuccess(this.user);
  final UserProfile user;
}

class AuthFailure extends AuthResult {
  const AuthFailure(this.code);
  final String code;
}

/// Repository contract for authentication and profile persistence.
///
/// Implementations may talk to a remote backend or to local secure storage
/// during development (offline-first mock).
abstract class IAuthRepository {
  /// Attempts login with email/password.
  Future<AuthResult> login(String email, String password);

  /// Registers a new account.
  Future<AuthResult> register(String email, String password, UserRole role);

  /// Logs the current user out and clears stored tokens.
  Future<void> logout();

  /// Refreshes the access token when expired.
  Future<AuthResult> refreshToken();

  /// Returns the currently persisted user profile, if any.
  Future<UserProfile?> getCurrentUser();

  /// Saves profile information for the current user.
  Future<UserProfile> saveProfile({
    required String fullName,
    String? phone,
    required NotificationPrefs notificationPrefs,
    String? ageGroup,
    String? usageGoal,
    List<String>? sensoryPreferences,
  });

  /// Saves a caregiver-managed child profile.
  Future<ChildProfile> saveChildProfile(ChildProfile child);

  /// Returns the persisted child profile, if any.
  Future<ChildProfile?> getChildProfile();

  /// Whether an authenticated session exists and is not expired.
  Future<bool> isAuthenticated();
}
