import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sensonova_mobile/core/l10n/app_localizations.dart';
import 'package:sensonova_mobile/domain/entities/intervention_event.dart';
import 'package:sensonova_mobile/presentation/screens/history/event_detail_screen.dart';
import 'package:sensonova_mobile/presentation/widgets/figma/figma_card.dart';

Widget _buildApp({required InterventionEvent event}) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: EventDetailScreen(event: event),
  );
}

void main() {
  group('EventDetailScreen', () {
    final event = InterventionEvent(
      id: 'test-1',
      deviceId: 'fake-device-001',
      detectedAt: DateTime(2026, 6, 10, 14, 30),
      detectionMarkers: ['emg_spike'],
      interventionType: 'pressure',
      modalities: ['pressure', 'vibration'],
      durationSec: 120,
      intensity: 60,
      outcomeStatus: InterventionOutcome.improved,
      recoveryTimeSec: 180,
      effectivenessPct: 85.0,
    );

    testWidgets('renders detail title and event info', (tester) async {
      await tester.pumpWidget(_buildApp(event: event));
      await tester.pumpAndSettle();

      expect(find.text('Event Details'), findsOneWidget);
      expect(find.textContaining('test-1'), findsOneWidget);
      expect(find.text('pressure'), findsWidgets);
      expect(find.text('Successful return to baseline', skipOffstage: false), findsWidgets);
      expect(find.text('85%', skipOffstage: false), findsOneWidget);
      expect(find.byType(FigmaCard), findsAtLeastNWidgets(1));
    });
  });
}
