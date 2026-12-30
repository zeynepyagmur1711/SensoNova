import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/sensor_reading.dart';
import '../../domain/entities/regulation_state.dart';
import 'ble_provider.dart';

// Live sensor stream from BLE service
final sensorStreamProvider = StreamProvider<SensorReading>((ref) {
  final service = ref.watch(bleServiceProvider);
  return service.sensorStream;
});

// Rolling 30-second sensor buffer
class SensorBufferNotifier extends Notifier<List<SensorReading>> {
  @override
  List<SensorReading> build() {
    ref.listen(sensorStreamProvider, (_, next) {
      next.whenData((reading) {
        final now = DateTime.now();
        final cutoff = now.subtract(const Duration(seconds: AppConstants.sensorBufferWindowSeconds));
        state = [...state.where((r) => r.ts.isAfter(cutoff)), reading];
      });
    });
    return [];
  }
}

final sensorBufferProvider = NotifierProvider<SensorBufferNotifier, List<SensorReading>>(
  SensorBufferNotifier.new,
);

// Derived regulation state from latest sensor reading
final regulationStateProvider = Provider<RegulationState>((ref) {
  final stream = ref.watch(sensorStreamProvider);
  return stream.when(
    data: (reading) {
      final score = reading.stressScore;
      if (score < 0.3) return RegulationState.stable;
      if (score < 0.5) return RegulationState.mildDysregulation;
      if (score < 0.7) return RegulationState.highRisk;
      return RegulationState.highRisk;
    },
    loading: () => RegulationState.noDevice,
    error: (_, __) => RegulationState.noDevice,
  );
});

// Latest sensor reading (convenience)
final latestSensorReadingProvider = Provider<SensorReading?>((ref) {
  return ref.watch(sensorStreamProvider).valueOrNull;
});
