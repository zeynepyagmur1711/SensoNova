import 'package:sensonova_mobile/domain/entities/intervention_log_entry.dart';
import 'package:sensonova_mobile/domain/repositories/i_intervention_log_repository.dart';

class InMemoryInterventionLogRepository implements IInterventionLogRepository {
  final _entries = <InterventionLogEntry>[];

  @override
  Future<List<InterventionLogEntry>> getAll() async => List.unmodifiable(_entries);

  @override
  Future<InterventionLogEntry> add(InterventionLogEntry entry) async {
    final saved = entry.copyWith(
      id: entry.id.isEmpty ? 'mock-${_entries.length + 1}' : entry.id,
    );
    _entries.add(saved);
    return saved;
  }

  @override
  Future<void> clear() async => _entries.clear();
}
