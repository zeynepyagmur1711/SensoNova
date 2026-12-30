import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/intervention/secure_intervention_log_repository.dart';
import '../../domain/entities/haptic_command.dart';
import '../../domain/entities/intervention_log_entry.dart';
import '../../domain/repositories/i_intervention_log_repository.dart';

final interventionLogRepositoryProvider = Provider<IInterventionLogRepository>(
  (ref) => SecureInterventionLogRepository(),
);

final interventionLogProvider =
    AsyncNotifierProvider<InterventionLogNotifier, List<InterventionLogEntry>>(
  InterventionLogNotifier.new,
);

class InterventionLogNotifier extends AsyncNotifier<List<InterventionLogEntry>> {
  IInterventionLogRepository get _repo => ref.read(interventionLogRepositoryProvider);

  @override
  Future<List<InterventionLogEntry>> build() async => _repo.getAll();

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_repo.getAll);
  }

  Future<InterventionLogEntry> logHapticCommand(HapticCommand command, {int? durationSec}) async {
    final entry = InterventionLogEntry(
      id: '',
      deviceId: command.deviceId,
      commandType: _commandTypeName(command.commandType),
      startedAt: command.sentAt,
      pressure: command.pressure,
      vibrationMode: command.vibrationMode.name,
      vibrationIntensity: command.vibrationIntensity,
      durationSec: durationSec,
    );
    final saved = await _repo.add(entry);
    state = AsyncData([...state.valueOrNull ?? [], saved]);
    return saved;
  }

  Future<InterventionLogEntry> logEmergency(String deviceId) async {
    final entry = InterventionLogEntry(
      id: '',
      deviceId: deviceId,
      commandType: 'emergency',
      startedAt: DateTime.now(),
    );
    final saved = await _repo.add(entry);
    state = AsyncData([...state.valueOrNull ?? [], saved]);
    return saved;
  }

  Future<void> clear() async {
    await _repo.clear();
    state = const AsyncData([]);
  }

  String _commandTypeName(HapticCommandType type) {
    switch (type) {
      case HapticCommandType.pressure:
        return 'pressure';
      case HapticCommandType.vibration:
        return 'vibration';
      case HapticCommandType.emergencyStop:
        return 'emergency_stop';
    }
  }
}
