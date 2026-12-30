import 'dart:convert';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../domain/entities/intervention_log_entry.dart';
import '../../domain/repositories/i_intervention_log_repository.dart';

/// Local audit log for manual interventions.
///
/// Stores entries as a JSON array in secure storage. When Isar is introduced
/// in M3, this implementation can be replaced without touching callers.
class SecureInterventionLogRepository implements IInterventionLogRepository {
  static const _storage = FlutterSecureStorage();
  static const _key = 'intervention_log';

  @override
  Future<List<InterventionLogEntry>> getAll() async {
    final raw = await _storage.read(key: _key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => InterventionLogEntry.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<InterventionLogEntry> add(InterventionLogEntry entry) async {
    final entries = await getAll();
    final saved = entry.copyWith(
      id: entry.id.isEmpty ? _uuid() : entry.id,
    );
    entries.add(saved);
    await _storage.write(key: _key, value: jsonEncode(entries));
    return saved;
  }

  @override
  Future<void> clear() async {
    await _storage.delete(key: _key);
  }

  String _uuid() {
    final rand = Random.secure();
    final bytes = List<int>.generate(16, (_) => rand.nextInt(256));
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
}
