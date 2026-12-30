import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

import '../../domain/entities/child_profile.dart';
import '../../domain/entities/notification_prefs.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/entities/user_role.dart';
import '../../domain/repositories/i_auth_repository.dart';
import 'secure_token_storage.dart';

/// Development-only auth repository that simulates a backend.
///
/// Credentials and profiles are persisted in secure storage so that a newly
/// registered account survives app restarts during development.
class FakeAuthRepository implements IAuthRepository {
  FakeAuthRepository({SecureTokenStorage? storage})
      : _storage = storage ?? const FlutterSecureTokenStorage();

  final SecureTokenStorage _storage;
  static const _secret = 'sensonova-dev-secret-do-not-use-in-production';

  static final _mockUsers = <String, Map<String, String>>{
    'test@patient.com': {
      'id': 'mock-patient-001',
      'password': 'Test123!',
      'role': 'patient',
    },
    'test@caregiver.com': {
      'id': 'mock-caregiver-001',
      'password': 'Test123!',
      'role': 'caregiver',
    },
    'test@therapist.com': {
      'id': 'mock-therapist-001',
      'password': 'Test123!',
      'role': 'therapist',
    },
    'locked@example.com': {
      'id': 'mock-locked-001',
      'password': 'Test123!',
      'role': 'patient',
      'locked': 'true',
    },
  };

  @override
  Future<AuthResult> login(String email, String password) async {
    final normalized = email.trim().toLowerCase();
    final users = await _loadUsers();
    final user = users[normalized];

    if (user == null) {
      return const AuthFailure('auth_error_invalid_credentials');
    }
    if (user['locked'] == 'true') {
      return const AuthFailure('auth_error_account_locked');
    }
    if (user['password'] != password) {
      return const AuthFailure('auth_error_invalid_credentials');
    }

    final profile = await _buildProfile(
      id: user['id']!,
      email: normalized,
      role: _roleFromString(user['role']!),
    );
    await _persistSession(profile);
    return AuthSuccess(profile);
  }

  @override
  Future<AuthResult> register(String email, String password, UserRole role) async {
    final normalized = email.trim().toLowerCase();
    if (!_isValidEmail(normalized)) {
      return const AuthFailure('auth_error_invalid_email');
    }
    if (!_isValidPassword(password)) {
      return const AuthFailure('auth_error_weak_password');
    }

    final users = await _loadUsers();
    if (users.containsKey(normalized)) {
      return const AuthFailure('auth_error_email_in_use');
    }

    final id = _uuid();
    users[normalized] = {
      'id': id,
      'password': password,
      'role': role.name,
    };
    await _storage.writeMockUsers(users);

    final profile = await _buildProfile(
      id: id,
      email: normalized,
      role: role,
    );
    await _persistSession(profile);
    return AuthSuccess(profile);
  }

  @override
  Future<void> logout() async {
    await _storage.deleteAll();
  }

  @override
  Future<AuthResult> refreshToken() async {
    final user = await getCurrentUser();
    if (user == null) {
      return const AuthFailure('auth_error_session_expired');
    }
    await _persistSession(user);
    return AuthSuccess(user);
  }

  @override
  Future<UserProfile?> getCurrentUser() async {
    final profileJson = await _storage.readProfile();
    if (profileJson == null) return null;
    try {
      return UserProfile.fromJson(profileJson);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> isAuthenticated() async {
    final expiresAt = await _storage.readTokenExpiresAt();
    return expiresAt != null && DateTime.now().isBefore(expiresAt);
  }

  @override
  Future<UserProfile> saveProfile({
    required String fullName,
    String? phone,
    required NotificationPrefs notificationPrefs,
    String? ageGroup,
    String? usageGoal,
    List<String>? sensoryPreferences,
  }) async {
    final current = await getCurrentUser();
    if (current == null) {
      throw StateError('No authenticated user');
    }
    final updated = current.copyWith(
      fullName: fullName,
      phone: phone,
      notificationPrefs: notificationPrefs,
      ageGroup: ageGroup,
      usageGoal: usageGoal,
      sensoryPreferences: sensoryPreferences,
    );
    await _storage.writeProfile(updated.toJson());
    return updated;
  }

  @override
  Future<ChildProfile> saveChildProfile(ChildProfile child) async {
    await _storage.writeChildProfile(child.toJson());
    return child;
  }

  @override
  Future<ChildProfile?> getChildProfile() async {
    final json = await _storage.readChildProfile();
    if (json == null) return null;
    try {
      return ChildProfile.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, Map<String, String>>> _loadUsers() async {
    final stored = await _storage.readMockUsers();
    final base = Map<String, Map<String, String>>.from(
      _mockUsers.map((k, v) => MapEntry(k, Map<String, String>.from(v))),
    );
    if (stored != null) {
      for (final entry in stored.entries) {
        final value = entry.value;
        if (value is Map<String, dynamic>) {
          base[entry.key] = value.map(
            (k, v) => MapEntry(k, v?.toString() ?? ''),
          );
        }
      }
    }
    return base;
  }

  Future<UserProfile> _buildProfile({
    required String id,
    required String email,
    required UserRole role,
  }) async {
    final existing = await getCurrentUser();
    final lang = await _storage.readPreferredLanguage() ?? 'en';
    return UserProfile(
      id: id,
      email: email,
      fullName: existing?.fullName ?? '',
      phone: existing?.phone,
      role: role,
      languagePref: lang,
      notificationPrefs: existing?.notificationPrefs ?? const NotificationPrefs(),
      createdAt: existing?.createdAt ?? DateTime.now().toUtc(),
    );
  }

  Future<void> _persistSession(UserProfile profile) async {
    final now = DateTime.now().toUtc();
    final expiresAt = now.add(const Duration(days: 7));
    final token = _createJwt(
      subject: profile.id,
      role: profile.role.name,
      issuedAt: now,
      expiresAt: expiresAt,
    );

    await _storage.writeAccessToken(token);
    await _storage.writeRefreshToken(_refreshToken(profile.id));
    await _storage.writeUserId(profile.id);
    await _storage.writeTokenExpiresAt(expiresAt);
    await _storage.writeProfile(profile.toJson());
  }

  String _createJwt({
    required String subject,
    required String role,
    required DateTime issuedAt,
    required DateTime expiresAt,
  }) {
    final header = base64Url.encode(utf8.encode(jsonEncode({
      'alg': 'HS256',
      'typ': 'JWT',
    })));
    final payload = base64Url.encode(utf8.encode(jsonEncode({
      'sub': subject,
      'role': role,
      'iat': issuedAt.millisecondsSinceEpoch ~/ 1000,
      'exp': expiresAt.millisecondsSinceEpoch ~/ 1000,
    })));
    final signature = _hmac('$header.$payload');
    return '$header.$payload.$signature';
  }

  String _refreshToken(String userId) {
    final payload = base64Url.encode(utf8.encode(jsonEncode({
      'sub': userId,
      'type': 'refresh',
      'iat': DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000,
    })));
    return 'refresh.$payload.${_hmac(payload)}';
  }

  String _hmac(String input) {
    final bytes = Hmac(sha256, utf8.encode(_secret)).convert(utf8.encode(input));
    return base64Url.encode(bytes.bytes);
  }

  String _uuid() {
    final rand = Random.secure();
    final bytes = List<int>.generate(16, (_) => rand.nextInt(256));
    // Version 4 UUID bits.
    bytes[6] = (bytes[6] & 0x0F) | 0x40;
    bytes[8] = (bytes[8] & 0x3F) | 0x80;
    final parts = [
      bytes.sublist(0, 4).map(_byteHex).join(),
      bytes.sublist(4, 6).map(_byteHex).join(),
      bytes.sublist(6, 8).map(_byteHex).join(),
      bytes.sublist(8, 10).map(_byteHex).join(),
      bytes.sublist(10, 16).map(_byteHex).join(),
    ];
    return parts.join('-');
  }

  String _byteHex(int b) => b.toRadixString(16).padLeft(2, '0');

  UserRole _roleFromString(String value) {
    switch (value) {
      case 'caregiver':
        return UserRole.caregiver;
      case 'therapist':
        return UserRole.therapist;
      case 'patient':
      default:
        return UserRole.patient;
    }
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w\.-]+@[\w\.-]+\.\w+$').hasMatch(email);
  }

  bool _isValidPassword(String password) {
    return password.length >= 8 &&
        RegExp(r'[A-Z]').hasMatch(password) &&
        RegExp(r'[a-z]').hasMatch(password) &&
        RegExp(r'[0-9]').hasMatch(password) &&
        RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=\[\]\\/]').hasMatch(password);
  }
}
