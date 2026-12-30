enum InterventionOutcome { improved, partial, noChange }

class InterventionEvent {
  const InterventionEvent({
    required this.id,
    required this.deviceId,
    required this.detectedAt,
    required this.detectionMarkers,
    required this.interventionType,
    required this.modalities,
    required this.durationSec,
    required this.intensity,
    this.outcomeStatus,
    this.recoveryTimeSec,
    this.effectivenessPct,
  });

  final String id;
  final String deviceId;
  final DateTime detectedAt;
  final List<String> detectionMarkers;
  final String interventionType;
  final List<String> modalities;
  final int durationSec;
  final int intensity;
  final InterventionOutcome? outcomeStatus;
  final int? recoveryTimeSec;
  final double? effectivenessPct;
}
