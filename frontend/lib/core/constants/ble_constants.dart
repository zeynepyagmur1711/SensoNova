// BLE GATT UUID'leri — OQ-10: Firmware onayı bekleniyor.
// Bu UUID'ler placeholder'dır; firmware lead onayı sonrası güncellenecek.
abstract final class BleConstants {
  // Service 1: Sensor Telemetry
  static const telemetryServiceUuid = '6e400001-b5a3-f393-e0a9-e50e24dcca9e';
  static const sensorDataCharUuid = '6e400002-b5a3-f393-e0a9-e50e24dcca9e';
  static const rawStreamCharUuid = '6e400003-b5a3-f393-e0a9-e50e24dcca9e';

  // Service 2: Haptic Control — OQ-10 beklemede
  static const hapticServiceUuid = '6e400010-b5a3-f393-e0a9-e50e24dcca9e';
  static const pressureCmdCharUuid = '6e400011-b5a3-f393-e0a9-e50e24dcca9e';
  static const vibrationCmdCharUuid = '6e400012-b5a3-f393-e0a9-e50e24dcca9e';
  static const emergencyStopCharUuid = '6e400013-b5a3-f393-e0a9-e50e24dcca9e';

  // Service 3: Calibration & Config — OQ-10 beklemede
  static const calibServiceUuid = '6e400020-b5a3-f393-e0a9-e50e24dcca9e';
  static const baselineCtrlCharUuid = '6e400021-b5a3-f393-e0a9-e50e24dcca9e';
  static const baselineDataCharUuid = '6e400022-b5a3-f393-e0a9-e50e24dcca9e';
  static const userThresholdsCharUuid = '6e400023-b5a3-f393-e0a9-e50e24dcca9e';

  // Service 4: Device Info (SIG standard)
  static const deviceInfoServiceUuid = '0000180a-0000-1000-8000-00805f9b34fb';

  // Service 5: Battery (SIG standard)
  static const batteryServiceUuid = '0000180f-0000-1000-8000-00805f9b34fb';
  static const batteryLevelCharUuid = '00002a19-0000-1000-8000-00805f9b34fb';

  // Service 6: OTA Update
  static const otaServiceUuid = '6e400030-b5a3-f393-e0a9-e50e24dcca9e';
  static const modelControlCharUuid = '6e400031-b5a3-f393-e0a9-e50e24dcca9e';
  static const modelChunkCharUuid = '6e400032-b5a3-f393-e0a9-e50e24dcca9e';
  static const modelStatusCharUuid = '6e400033-b5a3-f393-e0a9-e50e24dcca9e';
  static const modelChecksumCharUuid = '6e400034-b5a3-f393-e0a9-e50e24dcca9e';

  static const deviceNamePrefix = 'SensoNova';
  static const maxMtuSize = 512;
}
