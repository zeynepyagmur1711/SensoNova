import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:sensonova_mobile/core/l10n/app_localizations.dart';
import 'package:sensonova_mobile/data/ble/fake_ble_service.dart';
import 'package:sensonova_mobile/domain/repositories/i_ble_repository.dart';
import 'package:sensonova_mobile/presentation/providers/ble_provider.dart';
import 'package:sensonova_mobile/presentation/screens/baseline/baseline_collection_screen.dart';

GoRouter _testRouter({required Widget home}) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (_, __) => home),
    ],
  );
}

Widget _buildApp() {
  return ProviderScope(
    overrides: [
      bleServiceProvider.overrideWithValue(FakeBleService()),
      bleConnectionStateProvider.overrideWith(
        (ref) => Stream.value(BleConnectionState.active),
      ),
    ],
    child: MaterialApp.router(
      routerConfig: _testRouter(home: const BaselineCollectionScreen()),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

void main() {
  group('BaselineCollectionScreen', () {
    testWidgets('renders title and start button', (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pumpAndSettle();

      expect(find.text('Baseline Collection'), findsOneWidget);
      expect(find.text('Start Baseline', skipOffstage: false), findsOneWidget);
    });
  });
}
