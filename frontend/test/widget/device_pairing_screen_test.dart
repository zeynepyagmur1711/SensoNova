import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sensonova_mobile/core/l10n/app_localizations.dart';
import 'package:sensonova_mobile/core/l10n/app_localizations_en.dart';
import 'package:sensonova_mobile/domain/repositories/i_ble_repository.dart';
import 'package:sensonova_mobile/presentation/providers/ble_provider.dart';
import 'package:sensonova_mobile/presentation/screens/settings/device_pairing_screen.dart';

Widget _buildApp({required BleConnectionState bleState}) {
  return ProviderScope(
    overrides: [
      bleConnectionStateProvider.overrideWith(
        (ref) => Stream.value(bleState),
      ),
    ],
    child: MaterialApp(
      home: const DevicePairingScreen(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

void main() {
  group('DevicePairingScreen', () {
    testWidgets('renders title and scan button', (tester) async {
      await tester.pumpWidget(_buildApp(bleState: BleConnectionState.idle));
      await tester.pumpAndSettle();

      final l10n = AppLocalizationsEn();
      expect(find.text(l10n.pairing_title), findsOneWidget);
      expect(find.text(l10n.pairing_subtitle), findsOneWidget);
      expect(find.text(l10n.pairing_scan), findsOneWidget);
      expect(find.text(l10n.pairing_disconnect), findsOneWidget);
    });

    testWidgets('shows scanning status', (tester) async {
      await tester.pumpWidget(_buildApp(
        bleState: BleConnectionState.scanning,
      ));
      await tester.pump(const Duration(milliseconds: 100));

      final l10n = AppLocalizationsEn();
      expect(find.text(l10n.ble_scanning), findsOneWidget);
    });

    testWidgets('shows connected status and success message', (tester) async {
      await tester.pumpWidget(_buildApp(
        bleState: BleConnectionState.active,
      ));
      await tester.pumpAndSettle();

      final l10n = AppLocalizationsEn();
      expect(find.text(l10n.status_connected), findsOneWidget);
      expect(find.text(l10n.pairing_success), findsOneWidget);
    });

    testWidgets('shows error status on connection failure', (tester) async {
      await tester.pumpWidget(_buildApp(
        bleState: BleConnectionState.connectFailed,
      ));
      await tester.pump(const Duration(milliseconds: 100));

      final l10n = AppLocalizationsEn();
      expect(find.text(l10n.ble_connectFailed), findsOneWidget);
    });
  });
}
