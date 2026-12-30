sealed class AppException implements Exception {
  const AppException(this.message);
  final String message;
}

final class BleException extends AppException {
  const BleException(super.message, {this.code});
  final String? code;
}

final class MqttException extends AppException {
  const MqttException(super.message);
}

final class ApiException extends AppException {
  const ApiException(super.message, {this.statusCode});
  final int? statusCode;
}

final class StorageException extends AppException {
  const StorageException(super.message);
}

final class ParseException extends AppException {
  const ParseException(super.message);
}
