import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sensonova_mobile/core/l10n/app_localizations.dart';
import 'package:sensonova_mobile/domain/entities/appointment.dart';
import 'package:sensonova_mobile/presentation/providers/appointments_provider.dart';
import 'package:sensonova_mobile/presentation/screens/appointments/appointments_screen.dart';
import 'package:sensonova_mobile/presentation/widgets/figma/figma_card.dart';

Widget _buildApp({
  List<Appointment>? appointments,
  AppointmentTab? initialTab,
}) {
  return ProviderScope(
    overrides: [
      if (appointments != null)
        appointmentsProvider.overrideWith((ref) async => appointments),
      if (initialTab != null)
        appointmentTabProvider.overrideWith((ref) => initialTab),
    ],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const AppointmentsScreen(),
    ),
  );
}

void main() {
  group('AppointmentsScreen', () {
    testWidgets('renders title, subtitle and tabs', (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pumpAndSettle();

      expect(find.text('Appointments'), findsOneWidget);
      expect(find.text('Therapy sessions & check-ins'), findsOneWidget);
      expect(find.text('Upcoming'), findsOneWidget);
      expect(find.text('Past'), findsOneWidget);
    });

    testWidgets('shows appointment cards', (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pumpAndSettle();

      expect(find.byType(FigmaCard), findsAtLeastNWidgets(1));
    });

    testWidgets('shows upcoming empty state', (tester) async {
      await tester.pumpWidget(_buildApp(appointments: []));
      await tester.pumpAndSettle();

      expect(find.text('No upcoming appointments'), findsOneWidget);
      expect(
        find.text('Schedule your next therapy session'),
        findsOneWidget,
      );
    });

    testWidgets('shows past empty state', (tester) async {
      await tester.pumpWidget(_buildApp(
        appointments: [],
        initialTab: AppointmentTab.past,
      ));
      await tester.pumpAndSettle();

      expect(find.text('No past appointments'), findsOneWidget);
    });

    testWidgets('switches to past tab and shows completed label',
        (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Past'));
      await tester.pumpAndSettle();

      expect(find.text('Completed'), findsWidgets);
    });
  });
}
