import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:sensonova_mobile/core/l10n/app_localizations.dart';
import 'package:sensonova_mobile/domain/repositories/i_ble_repository.dart';
import 'package:sensonova_mobile/presentation/providers/ble_provider.dart';
import 'package:sensonova_mobile/presentation/screens/live/live_status_screen.dart';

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
      bleConnectionStateProvider.overrideWith(
        (ref) => Stream.value(BleConnectionState.active),
      ),
    ],
    child: MaterialApp.router(
      routerConfig: _testRouter(home: const LiveStatusScreen()),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

void main() {
  group('LiveStatusScreen', () {
    testWidgets('renders title and regulation status', (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pumpAndSettle();

      expect(find.text('Live Status'), findsOneWidget);
      expect(find.text('Live Metrics'), findsOneWidget);
    });
  });
}
