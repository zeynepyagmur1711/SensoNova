import 'dart:async';
import '../../core/utils/logger.dart';
import '../../domain/repositories/i_ble_repository.dart';

// BLE state machine: IDLE→SCANNING→CONNECTING→DISCOVERING→SUBSCRIBING→ACTIVE
// On disconnect: ACTIVE→DISCONNECTED→exponential backoff→SCANNING
class BleStateMachine {
  final _stateController = StreamController<BleConnectionState>.broadcast();

  BleConnectionState _current = BleConnectionState.idle;
  int _reconnectAttempts = 0;
  Timer? _reconnectTimer;

  Stream<BleConnectionState> get stream => _stateController.stream;
  BleConnectionState get current => _current;

  void transition(BleConnectionState next) {
    if (_current == next) return;
    appLogger.d('BLE state: $_current → $next');
    _current = next;
    _stateController.add(next);
  }

  void onDisconnected({required Future<void> Function() reconnect}) {
    transition(BleConnectionState.disconnected);
    _scheduleReconnect(reconnect);
  }

  void _scheduleReconnect(Future<void> Function() reconnect) {
    _reconnectTimer?.cancel();
    // Exponential backoff: 1s, 2s, 4s, 8s, 16s (max 5 attempts)
    if (_reconnectAttempts >= 5) {
      transition(BleConnectionState.scanFailed);
      return;
    }
    final delayMs = 1000 * (1 << _reconnectAttempts);
    _reconnectAttempts++;
    _reconnectTimer = Timer(Duration(milliseconds: delayMs), () async {
      transition(BleConnectionState.scanning);
      await reconnect();
    });
  }

  void onConnected() {
    _reconnectAttempts = 0;
    _reconnectTimer?.cancel();
  }

  void dispose() {
    _reconnectTimer?.cancel();
    _stateController.close();
  }
}
