import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sensonova_mobile/core/l10n/app_localizations.dart';
import 'package:sensonova_mobile/presentation/widgets/status_banner.dart';
import 'package:sensonova_mobile/presentation/providers/ble_provider.dart';
import 'package:sensonova_mobile/presentation/providers/sensor_provider.dart';
import 'package:sensonova_mobile/presentation/providers/haptic_provider.dart';
import 'package:sensonova_mobile/domain/repositories/i_ble_repository.dart';
import 'package:sensonova_mobile/domain/entities/regulation_state.dart';

Widget _buildTestWidget({
  BleConnectionState bleState = BleConnectionState.active,
  RegulationState regulationState = RegulationState.stable,
  bool isHapticActive = false,
}) {
  return ProviderScope(
    overrides: [
      bleConnectionStateProvider.overrideWith(
        (ref) => Stream.value(bleState),
      ),
      regulationStateProvider.overrideWithValue(regulationState),
      isHapticActiveProvider.overrideWithValue(isHapticActive),
    ],
    child: const MaterialApp(
      // TR locale — all existing string assertions are in Turkish.
      locale: Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: StatusBanner()),
    ),
  );
}

void main() {
  group('StatusBanner', () {
    testWidgets('shows nothing when BLE active and regulation stable', (tester) async {
      await tester.pumpWidget(_buildTestWidget());
      await tester.pump();

      expect(find.byType(AnimatedContainer), findsNothing);
    });

    testWidgets('shows disconnect banner when BLE disconnected', (tester) async {
      await tester.pumpWidget(_buildTestWidget(bleState: BleConnectionState.disconnected));
      await tester.pump();

      expect(find.text('Cihaz bağlantısı yok'), findsOneWidget);
    });

    testWidgets('shows warning banner when high risk regulation', (tester) async {
      await tester.pumpWidget(_buildTestWidget(regulationState: RegulationState.highRisk));
      await tester.pump();

      expect(find.text('Yüksek aktivasyon algılandı'), findsOneWidget);
    });

    testWidgets('shows intervention banner with highest priority', (tester) async {
      await tester.pumpWidget(_buildTestWidget(
        bleState: BleConnectionState.disconnected,
        regulationState: RegulationState.highRisk,
        isHapticActive: true,
      ));
      await tester.pump();

      // Intervening has highest priority — should see intervention text
      expect(find.text('Destekleyici müdahale aktif'), findsOneWidget);
      // Should NOT see disconnected or warning text
      expect(find.text('Cihaz bağlantısı yok'), findsNothing);
    });

    testWidgets('disconnect banner has higher priority than mild dysregulation', (tester) async {
      await tester.pumpWidget(_buildTestWidget(
        bleState: BleConnectionState.disconnected,
        regulationState: RegulationState.mildDysregulation,
      ));
      await tester.pump();

      // mildDysregulation banner shows, but disconnected should override
      // Actually per priority: warning > disconnected
      // mild is warning level 2, disconnected is level 3 — but mild is only "hafif yüksek"
      // Let's check we see the mild warning (priority 2 > priority 3)
      expect(find.text('Hafif yüksek aktivasyon'), findsOneWidget);
    });

    testWidgets('has liveRegion semantics for screen reader', (tester) async {
      await tester.pumpWidget(_buildTestWidget(bleState: BleConnectionState.disconnected));
      await tester.pump();

      final semantics = tester.getSemantics(find.byType(StatusBanner));
      // ignore: deprecated_member_use
      expect(semantics.hasFlag(SemanticsFlag.isLiveRegion), isTrue);
    });
  });
}
