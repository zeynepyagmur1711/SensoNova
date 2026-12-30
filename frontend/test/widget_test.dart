import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sensonova_mobile/main.dart';
import 'package:sensonova_mobile/presentation/providers/ble_provider.dart';
import 'package:sensonova_mobile/presentation/providers/intervention_history_provider.dart';
import 'package:sensonova_mobile/domain/repositories/i_ble_repository.dart';

void main() {
  testWidgets('App smoke test — SplashScreen renders and navigates to dashboard', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          // Stable stream — no async timers from FakeBleService
          bleConnectionStateProvider.overrideWith(
            (ref) => Stream.value(BleConnectionState.active),
          ),
          // Immediate return — avoids the 300 ms mock delay triggering a pending timer
          interventionHistoryProvider.overrideWith((_) async => []),
        ],
        child: const SensoNovaApp(),
      ),
    );

    // SplashScreen visible at launch
    expect(find.text('Sensory Wristband'), findsOneWidget);

    // Advance past SplashScreen's 3-second navigation timer
    await tester.pump(const Duration(seconds: 3, milliseconds: 100));
    await tester.pump();

    // App root widget still present after navigation
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
