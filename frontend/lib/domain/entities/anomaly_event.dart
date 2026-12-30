import 'sensor_reading.dart';

class AnomalyEvent {
  const AnomalyEvent({
    required this.id,
    required this.deviceId,
    required this.detectedAt,
    required this.activationScore,
    required this.sensorSnapshot,
    required this.triggerMarkers,
    this.interventionApplied = false,
    this.userFeedback,
  });

  final String id;
  final String deviceId;
  final DateTime detectedAt;

  // 0-1 range; UI label: "Aktivasyon Skoru"
  final double activationScore;
  final SensorReading sensorSnapshot;
  final List<String> triggerMarkers;
  final bool interventionApplied;

  // 'correct' | 'false_positive' | null
  final String? userFeedback;
}
