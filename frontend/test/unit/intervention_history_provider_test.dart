import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sensonova_mobile/presentation/providers/intervention_history_provider.dart';

void main() {
  group('interventionHistoryProvider', () {
    test('generates 15 mock events', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final events = await container.read(interventionHistoryProvider.future);
      expect(events.length, 15);
    });
  });

  group('filteredInterventionHistoryProvider', () {
    test('today filter returns only events from today', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(interventionHistoryFilterProvider.notifier).state =
          HistoryFilter.today;
      final events =
          await container.read(filteredInterventionHistoryProvider.future);

      final now = DateTime.now();
      for (final event in events) {
        final d = event.detectedAt;
        expect(d.year, now.year);
        expect(d.month, now.month);
        expect(d.day, now.day);
      }
    });

    test('week filter returns events within last 7 days', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(interventionHistoryFilterProvider.notifier).state =
          HistoryFilter.week;
      final events =
          await container.read(filteredInterventionHistoryProvider.future);
      final now = DateTime.now();

      for (final event in events) {
        expect(now.difference(event.detectedAt).inDays, lessThanOrEqualTo(7));
      }
    });

    test('month filter returns events within last 30 days', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(interventionHistoryFilterProvider.notifier).state =
          HistoryFilter.month;
      final events =
          await container.read(filteredInterventionHistoryProvider.future);
      final now = DateTime.now();

      for (final event in events) {
        expect(now.difference(event.detectedAt).inDays, lessThanOrEqualTo(30));
      }
    });

    test('default filter is week', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final state = container.read(interventionHistoryFilterProvider);
      expect(state, HistoryFilter.week);
    });
  });
}
