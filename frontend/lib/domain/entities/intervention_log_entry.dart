/// A single manual intervention command recorded for audit/debug purposes.
class InterventionLogEntry {
  const InterventionLogEntry({
    required this.id,
    required this.deviceId,
    required this.commandType,
    required this.startedAt,
    this.pressure,
    this.vibrationMode,
    this.vibrationIntensity,
    this.durationSec,
    this.notes,
  });

  final String id;
  final String deviceId;
  final String commandType; // 'pressure', 'vibration', 'emergency', 'baseline'
  final DateTime startedAt;
  final int? pressure;
  final String? vibrationMode;
  final int? vibrationIntensity;
  final int? durationSec;
  final String? notes;

  InterventionLogEntry copyWith({
    String? id,
    String? deviceId,
    String? commandType,
    DateTime? startedAt,
    int? pressure,
    String? vibrationMode,
    int? vibrationIntensity,
    int? durationSec,
    String? notes,
  }) {
    return InterventionLogEntry(
      id: id ?? this.id,
      deviceId: deviceId ?? this.deviceId,
      commandType: commandType ?? this.commandType,
      startedAt: startedAt ?? this.startedAt,
      pressure: pressure ?? this.pressure,
      vibrationMode: vibrationMode ?? this.vibrationMode,
      vibrationIntensity: vibrationIntensity ?? this.vibrationIntensity,
      durationSec: durationSec ?? this.durationSec,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'deviceId': deviceId,
        'commandType': commandType,
        'startedAt': startedAt.toIso8601String(),
        'pressure': pressure,
        'vibrationMode': vibrationMode,
        'vibrationIntensity': vibrationIntensity,
        'durationSec': durationSec,
        'notes': notes,
      };

  factory InterventionLogEntry.fromJson(Map<String, dynamic> json) {
    return InterventionLogEntry(
      id: json['id'] as String,
      deviceId: json['deviceId'] as String,
      commandType: json['commandType'] as String,
      startedAt: DateTime.parse(json['startedAt'] as String),
      pressure: json['pressure'] as int?,
      vibrationMode: json['vibrationMode'] as String?,
      vibrationIntensity: json['vibrationIntensity'] as int?,
      durationSec: json['durationSec'] as int?,
      notes: json['notes'] as String?,
    );
  }
}
