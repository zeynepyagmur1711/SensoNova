import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/ble/fake_ble_service.dart';
import '../../data/ble/ble_service.dart';
import '../../domain/repositories/i_ble_repository.dart';

// BLE service singleton — in tests, override with FakeBleService
final bleServiceProvider = Provider<BleService>((ref) {
  final service = FakeBleService();
  ref.onDispose(service.dispose);
  return service;
});

// BLE connection state stream
final bleConnectionStateProvider = StreamProvider<BleConnectionState>((ref) {
  final service = ref.watch(bleServiceProvider);
  // Auto-connect with fake device in debug mode
  service.connect('fake-device-001');
  return service.connectionState;
});
