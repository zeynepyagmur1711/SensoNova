import '../entities/sensor_reading.dart';

abstract interface class ISensorRepository {
  Stream<SensorReading> get sensorStream;
  Future<void> startListening();
  Future<void> stopListening();
}
