abstract final class MqttTopics {
  static String features(String userId, String deviceId) =>
      'telemetry/$userId/$deviceId/features';
  static String anomaly(String userId, String deviceId) =>
      'telemetry/$userId/$deviceId/anomaly';
  static String battery(String userId, String deviceId) =>
      'telemetry/$userId/$deviceId/battery';
  static String statusOnline(String deviceId) => 'status/$deviceId/online';
}

abstract final class MqttConstants {
  static const brokerHost = 'mqtt.sensonova.app';
  static const brokerPort = 8883;
  static const brokerWsPort = 443;
  static const keepAliveSeconds = 60;
  static const lwtPayload = '{"online": false}';
}
