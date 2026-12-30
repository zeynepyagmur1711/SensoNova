import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:sensonova_mobile/core/l10n/app_localizations.dart';
import 'package:sensonova_mobile/domain/entities/intervention_event.dart';
import 'package:sensonova_mobile/presentation/providers/intervention_history_provider.dart';
import 'package:sensonova_mobile/presentation/screens/history/intervention_history_screen.dart';
import 'package:sensonova_mobile/presentation/widgets/figma/figma_card.dart';

void _setLargeScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
}

GoRouter _testRouter({required Widget home}) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (_, __) => home),
    ],
  );
}

final _todayEvent = InterventionEvent(
  id: 'today-1',
  deviceId: 'fake-device-001',
  detectedAt: DateTime.now(),
  detectionMarkers: ['emg_spike'],
  interventionType: 'pressure',
  modalities: ['pressure'],
  durationSec: 60,
  intensity: 50,
);

final _allEvents = [
  _todayEvent,
  InterventionEvent(
    id: 'old-1',
    deviceId: 'fake-device-001',
    detectedAt: DateTime.now().subtract(const Duration(days: 2)),
    detectionMarkers: ['gsr_elevation'],
    interventionType: 'vibration',
    modalities: ['vibration'],
    durationSec: 90,
    intensity: 40,
  ),
];

Widget _buildApp() {
  return ProviderScope(
    overrides: [
      filteredInterventionHistoryProvider.overrideWith((ref) async {
        final filter = ref.watch(interventionHistoryFilterProvider);
        switch (filter) {
          case HistoryFilter.today:
            return [_todayEvent];
          case HistoryFilter.week:
          case HistoryFilter.month:
            return _allEvents;
        }
      }),
    ],
    child: MaterialApp.router(
      routerConfig: _testRouter(home: const InterventionHistoryScreen()),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

void main() {
  group('InterventionHistoryScreen', () {
    testWidgets('renders title and filter chips', (tester) async {
      _setLargeScreen(tester);
      await tester.pumpWidget(_buildApp());
      await tester.pumpAndSettle();

      expect(find.text('Intervention History'), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);
      expect(find.text('This Week'), findsOneWidget);
      expect(find.text('This Month'), findsOneWidget);
    });

    testWidgets('shows event cards in default Week filter', (tester) async {
      _setLargeScreen(tester);
      await tester.pumpWidget(_buildApp());
      await tester.pumpAndSettle();

      expect(find.byType(CustomScrollView), findsOneWidget);
      expect(find.byType(FigmaCard), findsAtLeastNWidgets(1));
    });

    testWidgets('switching to Today filter shows today events', (tester) async {
      _setLargeScreen(tester);
      await tester.pumpWidget(_buildApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Today'));
      await tester.pumpAndSettle();

      expect(find.text('DETECTED ISSUE'), findsOneWidget);
      expect(find.text('Sustained Physiological Elevation'), findsOneWidget);
    });

    testWidgets('switching to Today filter shows empty state when no events',
        (tester) async {
      _setLargeScreen(tester);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            filteredInterventionHistoryProvider.overrideWith((ref) async {
              ref.watch(interventionHistoryFilterProvider);
              return [];
            }),
          ],
          child: MaterialApp.router(
            routerConfig: _testRouter(home: const InterventionHistoryScreen()),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Today'));
      await tester.pumpAndSettle();

      expect(find.text('No intervention records for the selected period'),
          findsOneWidget);
    });

    testWidgets('tapping an event card navigates to detail', (tester) async {
      _setLargeScreen(tester);
      InterventionEvent? captured;
      final router = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(
            path: '/',
            builder: (_, __) => const InterventionHistoryScreen(),
          ),
          GoRoute(
            path: '/history/detail',
            builder: (ctx, state) {
              captured = state.extra as InterventionEvent;
              return const Scaffold(body: Text('Detail'));
            },
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final cardInkWell = find.descendant(
        of: find.byType(FigmaCard),
        matching: find.byType(InkWell),
      );
      expect(cardInkWell, findsAtLeastNWidgets(1));

      await tester.tap(cardInkWell.first);
      await tester.pumpAndSettle();

      expect(find.text('Detail'), findsOneWidget);
      expect(captured, isNotNull);
    });
  });
}
