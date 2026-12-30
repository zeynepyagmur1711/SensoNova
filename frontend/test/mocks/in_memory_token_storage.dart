import 'dart:convert';

import 'package:sensonova_mobile/data/auth/secure_token_storage.dart';

/// In-memory [SecureTokenStorage] for fast, hermetic unit tests.
class InMemoryTokenStorage implements SecureTokenStorage {
  final _store = <String, String>{};

  @override
  Future<String?> readAccessToken() async => _store['jwt_token'];
  @override
  Future<void> writeAccessToken(String value) async =>
      _store['jwt_token'] = value;

  @override
  Future<String?> readRefreshToken() async => _store['refresh_token'];
  @override
  Future<void> writeRefreshToken(String value) async =>
      _store['refresh_token'] = value;

  @override
  Future<String?> readUserId() async => _store['user_id'];
  @override
  Future<void> writeUserId(String value) async => _store['user_id'] = value;

  @override
  Future<DateTime?> readTokenExpiresAt() async {
    final raw = _store['token_expires_at'];
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  @override
  Future<void> writeTokenExpiresAt(DateTime value) async =>
      _store['token_expires_at'] = value.toIso8601String();

  @override
  Future<String?> readPreferredLanguage() async =>
      _store['preferred_language'];
  @override
  Future<void> writePreferredLanguage(String value) async =>
      _store['preferred_language'] = value;

  @override
  Future<Map<String, dynamic>?> readMockUsers() async {
    final raw = _store['mock_users'];
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>?;
  }

  @override
  Future<void> writeMockUsers(Map<String, dynamic> value) async =>
      _store['mock_users'] = jsonEncode(value);

  @override
  Future<Map<String, dynamic>?> readProfile() async {
    final raw = _store['mock_profile'];
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>?;
  }

  @override
  Future<void> writeProfile(Map<String, dynamic> value) async =>
      _store['mock_profile'] = jsonEncode(value);

  @override
  Future<Map<String, dynamic>?> readChildProfile() async {
    final raw = _store['mock_child_profile'];
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>?;
  }

  @override
  Future<void> writeChildProfile(Map<String, dynamic> value) async =>
      _store['mock_child_profile'] = jsonEncode(value);

  @override
  Future<void> deleteAll() async => _store.clear();
}
