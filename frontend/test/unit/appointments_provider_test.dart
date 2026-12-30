import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sensonova_mobile/presentation/providers/appointments_provider.dart';

void main() {
  group('appointmentsProvider', () {
    test('returns mock appointments', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final appointments = await container.read(appointmentsProvider.future);
      expect(appointments.length, 4);
    });
  });

  group('filteredAppointmentsProvider', () {
    test('upcoming tab returns only future appointments', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(appointmentTabProvider.notifier).state =
          AppointmentTab.upcoming;
      final filtered = await container.read(filteredAppointmentsProvider.future);

      expect(filtered.every((a) => a.isUpcoming), isTrue);
    });

    test('past tab returns only past appointments', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(appointmentTabProvider.notifier).state =
          AppointmentTab.past;
      final filtered = await container.read(filteredAppointmentsProvider.future);

      expect(filtered.every((a) => !a.isUpcoming), isTrue);
    });
  });
}
