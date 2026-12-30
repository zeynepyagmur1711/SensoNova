import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/ble/ble_service.dart';
import '../../domain/entities/haptic_command.dart';
import '../../domain/entities/regulation_state.dart';
import 'ble_provider.dart';

enum HapticState { idle, sending, active, failed }

class HapticNotifier extends AsyncNotifier<HapticState> {
  HapticCommand? _lastCommand;

  @override
  Future<HapticState> build() async => HapticState.idle;

  HapticCommand? get lastCommand => _lastCommand;

  BleService get _bleService => ref.read(bleServiceProvider);

  Future<void> sendPressure(int level, String deviceId) async {
    state = const AsyncValue.loading();
    try {
      final command = HapticCommand(
        commandType: HapticCommandType.pressure,
        deviceId: deviceId,
        sentAt: DateTime.now(),
        pressure: level,
      );
      _lastCommand = command;
      await _bleService.sendHapticCommand(command);
      state = const AsyncValue.data(HapticState.active);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> sendVibration({
    required VibrationMode mode,
    required int intensity,
    required String deviceId,
  }) async {
    state = const AsyncValue.loading();
    try {
      final command = HapticCommand(
        commandType: HapticCommandType.vibration,
        deviceId: deviceId,
        sentAt: DateTime.now(),
        vibrationMode: mode,
        vibrationIntensity: intensity,
      );
      _lastCommand = command;
      await _bleService.sendHapticCommand(command);
      state = const AsyncValue.data(HapticState.active);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> stop(String deviceId) async {
    try {
      final command = HapticCommand(
        commandType: HapticCommandType.emergencyStop,
        deviceId: deviceId,
        sentAt: DateTime.now(),
      );
      _lastCommand = command;
      await _bleService.sendHapticCommand(command);
      state = const AsyncValue.data(HapticState.idle);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final hapticCommandProvider =
    AsyncNotifierProvider<HapticNotifier, HapticState>(HapticNotifier.new);

// Convenience bool for StatusBanner priority logic
final isHapticActiveProvider = Provider<bool>((ref) {
  final state = ref.watch(hapticCommandProvider);
  return state.valueOrNull == HapticState.active;
});
