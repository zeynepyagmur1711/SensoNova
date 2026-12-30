import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persistent storage contract for tokens and lightweight session metadata.
abstract class SecureTokenStorage {
  Future<String?> readAccessToken();
  Future<void> writeAccessToken(String value);
  Future<String?> readRefreshToken();
  Future<void> writeRefreshToken(String value);
  Future<String?> readUserId();
  Future<void> writeUserId(String value);
  Future<DateTime?> readTokenExpiresAt();
  Future<void> writeTokenExpiresAt(DateTime value);
  Future<String?> readPreferredLanguage();
  Future<void> writePreferredLanguage(String value);
  Future<Map<String, dynamic>?> readMockUsers();
  Future<void> writeMockUsers(Map<String, dynamic> value);
  Future<Map<String, dynamic>?> readProfile();
  Future<void> writeProfile(Map<String, dynamic> value);
  Future<Map<String, dynamic>?> readChildProfile();
  Future<void> writeChildProfile(Map<String, dynamic> value);
  Future<void> deleteAll();
}

/// [SecureTokenStorage] implementation backed by [FlutterSecureStorage].
class FlutterSecureTokenStorage implements SecureTokenStorage {
  const FlutterSecureTokenStorage();
  static const _storage = FlutterSecureStorage();

  static const _keyAccessToken = 'jwt_token';
  static const _keyRefreshToken = 'refresh_token';
  static const _keyUserId = 'user_id';
  static const _keyTokenExpiresAt = 'token_expires_at';
  static const _keyPreferredLanguage = 'preferred_language';
  static const _keyUsers = 'mock_users';
  static const _keyProfile = 'mock_profile';
  static const _keyChildProfile = 'mock_child_profile';

  @override
  Future<String?> readAccessToken() => _storage.read(key: _keyAccessToken);
  @override
  Future<void> writeAccessToken(String value) =>
      _storage.write(key: _keyAccessToken, value: value);

  @override
  Future<String?> readRefreshToken() => _storage.read(key: _keyRefreshToken);
  @override
  Future<void> writeRefreshToken(String value) =>
      _storage.write(key: _keyRefreshToken, value: value);

  @override
  Future<String?> readUserId() => _storage.read(key: _keyUserId);
  @override
  Future<void> writeUserId(String value) =>
      _storage.write(key: _keyUserId, value: value);

  @override
  Future<DateTime?> readTokenExpiresAt() async {
    final raw = await _storage.read(key: _keyTokenExpiresAt);
    if (raw == null) return null;
    final parsed = DateTime.tryParse(raw);
    return parsed;
  }

  @override
  Future<void> writeTokenExpiresAt(DateTime value) =>
      _storage.write(key: _keyTokenExpiresAt, value: value.toIso8601String());

  @override
  Future<String?> readPreferredLanguage() =>
      _storage.read(key: _keyPreferredLanguage);
  @override
  Future<void> writePreferredLanguage(String value) =>
      _storage.write(key: _keyPreferredLanguage, value: value);

  @override
  Future<Map<String, dynamic>?> readMockUsers() async {
    final raw = await _storage.read(key: _keyUsers);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> writeMockUsers(Map<String, dynamic> value) =>
      _storage.write(key: _keyUsers, value: jsonEncode(value));

  @override
  Future<Map<String, dynamic>?> readProfile() async {
    final raw = await _storage.read(key: _keyProfile);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> writeProfile(Map<String, dynamic> value) =>
      _storage.write(key: _keyProfile, value: jsonEncode(value));

  @override
  Future<Map<String, dynamic>?> readChildProfile() async {
    final raw = await _storage.read(key: _keyChildProfile);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> writeChildProfile(Map<String, dynamic> value) =>
      _storage.write(key: _keyChildProfile, value: jsonEncode(value));

  @override
  Future<void> deleteAll() => _storage.deleteAll();
}
