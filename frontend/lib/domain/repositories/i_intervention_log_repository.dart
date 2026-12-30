import '../entities/intervention_log_entry.dart';

abstract class IInterventionLogRepository {
  Future<List<InterventionLogEntry>> getAll();
  Future<InterventionLogEntry> add(InterventionLogEntry entry);
  Future<void> clear();
}
