import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sensonova_mobile/core/l10n/app_localizations.dart';
import 'package:sensonova_mobile/presentation/widgets/sensor_card.dart';
import 'package:sensonova_mobile/domain/entities/regulation_state.dart';

void main() {
  group('SensorCard', () {
    Widget build({SensorStatus status = SensorStatus.optimal}) {
      return MaterialApp(
        // TR locale — existing assertions use Turkish status labels.
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SensorCard(
            sensorType: 'hr',
            label: 'Nabız',
            currentValue: '75',
            unit: 'BPM',
            status: status,
          ),
        ),
      );
    }

    testWidgets('renders label and value', (tester) async {
      await tester.pumpWidget(build());
      expect(find.text('Nabız'), findsOneWidget);
      expect(find.text('75'), findsOneWidget);
      expect(find.text('BPM'), findsOneWidget);
    });

    testWidgets('shows Optimal status label for optimal status', (tester) async {
      await tester.pumpWidget(build(status: SensorStatus.optimal));
      expect(find.text('Optimal'), findsOneWidget);
    });

    testWidgets('shows Yüksek label for elevated status', (tester) async {
      await tester.pumpWidget(build(status: SensorStatus.elevated));
      expect(find.text('Yüksek'), findsOneWidget);
    });

    testWidgets('shows baseline when provided', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          locale: Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SensorCard(
              sensorType: 'hr',
              label: 'Nabız',
              currentValue: '75',
              unit: 'BPM',
              status: SensorStatus.optimal,
              baselineValue: '68',
              deviation: '+7',
            ),
          ),
        ),
      );
      expect(find.textContaining('Ref:'), findsOneWidget);
      expect(find.textContaining('Sapma:'), findsOneWidget);
    });

    testWidgets('has accessibility semantics label', (tester) async {
      await tester.pumpWidget(build());
      final semantics = tester.getSemantics(find.byType(SensorCard));
      expect(semantics.label, contains('Nabız'));
    });
  });
}
