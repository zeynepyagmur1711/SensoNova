import 'package:flutter_test/flutter_test.dart';
import 'package:sensonova_mobile/domain/entities/intervention_log_entry.dart';

import '../mocks/in_memory_intervention_log_repository.dart';

void main() {
  group('InterventionLogRepository', () {
    late InMemoryInterventionLogRepository repo;

    setUp(() {
      repo = InMemoryInterventionLogRepository();
    });

    test('starts empty', () async {
      final entries = await repo.getAll();
      expect(entries, isEmpty);
    });

    test('add assigns id and returns entry', () async {
      final entry = InterventionLogEntry(
        id: '',
        deviceId: 'fake-device-001',
        commandType: 'pressure',
        startedAt: DateTime.now(),
        pressure: 50,
      );
      final saved = await repo.add(entry);

      expect(saved.id, isNotEmpty);
      expect(saved.pressure, 50);

      final entries = await repo.getAll();
      expect(entries.length, 1);
    });

    test('preserves provided id', () async {
      final entry = InterventionLogEntry(
        id: 'custom-id',
        deviceId: 'fake-device-001',
        commandType: 'vibration',
        startedAt: DateTime.now(),
      );
      final saved = await repo.add(entry);
      expect(saved.id, 'custom-id');
    });

    test('clear removes all entries', () async {
      await repo.add(InterventionLogEntry(
        id: '',
        deviceId: 'fake-device-001',
        commandType: 'emergency',
        startedAt: DateTime.now(),
      ));
      await repo.clear();
      final entries = await repo.getAll();
      expect(entries, isEmpty);
    });
  });
}
