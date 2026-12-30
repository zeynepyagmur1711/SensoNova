class SensorReading {
  const SensorReading({
    required this.ts,
    required this.emgRms,
    required this.gsrScl,
    required this.gsrScrPeaks,
    required this.hr,
    required this.hrvRmssd,
    required this.hrvSdnn,
    required this.temp,
    required this.imuActivity,
    required this.stressScore,
    required this.battery,
    required this.deviceId,
  });

  final DateTime ts;
  final double emgRms;
  final double gsrScl;
  final int gsrScrPeaks;
  final int hr;
  final double hrvRmssd;
  final double hrvSdnn;
  final double temp;
  final double imuActivity;

  // Activation score 0-1 (terminology: Bölüm 2.2)
  final double stressScore;
  final int battery;
  final String deviceId;

  SensorReading copyWith({
    DateTime? ts,
    double? emgRms,
    double? gsrScl,
    int? gsrScrPeaks,
    int? hr,
    double? hrvRmssd,
    double? hrvSdnn,
    double? temp,
    double? imuActivity,
    double? stressScore,
    int? battery,
    String? deviceId,
  }) =>
      SensorReading(
        ts: ts ?? this.ts,
        emgRms: emgRms ?? this.emgRms,
        gsrScl: gsrScl ?? this.gsrScl,
        gsrScrPeaks: gsrScrPeaks ?? this.gsrScrPeaks,
        hr: hr ?? this.hr,
        hrvRmssd: hrvRmssd ?? this.hrvRmssd,
        hrvSdnn: hrvSdnn ?? this.hrvSdnn,
        temp: temp ?? this.temp,
        imuActivity: imuActivity ?? this.imuActivity,
        stressScore: stressScore ?? this.stressScore,
        battery: battery ?? this.battery,
        deviceId: deviceId ?? this.deviceId,
      );

  factory SensorReading.fromJson(Map<String, dynamic> json) => SensorReading(
        ts: DateTime.fromMillisecondsSinceEpoch(json['ts'] as int),
        emgRms: (json['emg_rms'] as num).toDouble(),
        gsrScl: (json['gsr_scl'] as num).toDouble(),
        gsrScrPeaks: json['gsr_scr_peaks'] as int,
        hr: json['hr'] as int,
        hrvRmssd: (json['hrv_rmssd'] as num).toDouble(),
        hrvSdnn: (json['hrv_sdnn'] as num).toDouble(),
        temp: (json['temp'] as num).toDouble(),
        imuActivity: (json['imu_activity'] as num).toDouble(),
        stressScore: (json['stress_score'] as num).toDouble(),
        battery: json['battery'] as int,
        deviceId: json['device_id'] as String,
      );

  Map<String, dynamic> toJson() => {
        'ts': ts.millisecondsSinceEpoch,
        'emg_rms': emgRms,
        'gsr_scl': gsrScl,
        'gsr_scr_peaks': gsrScrPeaks,
        'hr': hr,
        'hrv_rmssd': hrvRmssd,
        'hrv_sdnn': hrvSdnn,
        'temp': temp,
        'imu_activity': imuActivity,
        'stress_score': stressScore,
        'battery': battery,
        'device_id': deviceId,
      };
}
