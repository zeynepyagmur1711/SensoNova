import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/intervention_event.dart';

/// Date filter for the intervention history list.
enum HistoryFilter { today, week, month }

final interventionHistoryFilterProvider = StateProvider<HistoryFilter>(
  (ref) => HistoryFilter.week,
);

/// Mock intervention history — real REST endpoint in M4 milestone.
final interventionHistoryProvider =
    FutureProvider<List<InterventionEvent>>((ref) async {
  await Future.delayed(const Duration(milliseconds: 300));
  final now = DateTime.now();
  return _generateMockEvents(now);
});

/// Filtered view of [interventionHistoryProvider].
final filteredInterventionHistoryProvider =
    FutureProvider<List<InterventionEvent>>((ref) async {
  final all = await ref.watch(interventionHistoryProvider.future);
  final filter = ref.watch(interventionHistoryFilterProvider);
  final now = DateTime.now();

  return all.where((event) {
    final d = event.detectedAt;
    switch (filter) {
      case HistoryFilter.today:
        return d.year == now.year && d.month == now.month && d.day == now.day;
      case HistoryFilter.week:
        return now.difference(d) <= const Duration(days: 7);
      case HistoryFilter.month:
        return now.difference(d) <= const Duration(days: 30);
    }
  }).toList();
});

List<InterventionEvent> _generateMockEvents(DateTime now) {
  return [
    InterventionEvent(
      id: 'mock-1',
      deviceId: 'fake-device-001',
      detectedAt: now.subtract(const Duration(hours: 2)),
      detectionMarkers: ['emg_spike', 'gsr_elevation'],
      interventionType: 'pressure',
      modalities: ['pressure', 'vibration'],
      durationSec: 120,
      intensity: 60,
      outcomeStatus: InterventionOutcome.improved,
      recoveryTimeSec: 180,
      effectivenessPct: 85.0,
    ),
    InterventionEvent(
      id: 'mock-2',
      deviceId: 'fake-device-001',
      detectedAt: now.subtract(const Duration(hours: 5)),
      detectionMarkers: ['hr_elevation'],
      interventionType: 'vibration',
      modalities: ['vibration'],
      durationSec: 90,
      intensity: 40,
      outcomeStatus: InterventionOutcome.partial,
      recoveryTimeSec: 300,
      effectivenessPct: 60.0,
    ),
    InterventionEvent(
      id: 'mock-3',
      deviceId: 'fake-device-001',
      detectedAt: now.subtract(const Duration(hours: 8)),
      detectionMarkers: ['emg_spike'],
      interventionType: 'pressure',
      modalities: ['pressure'],
      durationSec: 60,
      intensity: 70,
      outcomeStatus: InterventionOutcome.improved,
      recoveryTimeSec: 150,
      effectivenessPct: 92.0,
    ),
    InterventionEvent(
      id: 'mock-4',
      deviceId: 'fake-device-001',
      detectedAt: now.subtract(const Duration(hours: 14)),
      detectionMarkers: ['gsr_elevation', 'hr_elevation'],
      interventionType: 'combined',
      modalities: ['pressure', 'vibration'],
      durationSec: 150,
      intensity: 55,
      outcomeStatus: InterventionOutcome.noChange,
      recoveryTimeSec: 600,
      effectivenessPct: 30.0,
    ),
    InterventionEvent(
      id: 'mock-5',
      deviceId: 'fake-device-001',
      detectedAt: now.subtract(const Duration(days: 1, hours: 3)),
      detectionMarkers: ['emg_spike', 'hr_elevation'],
      interventionType: 'pressure',
      modalities: ['pressure', 'vibration'],
      durationSec: 110,
      intensity: 65,
      outcomeStatus: InterventionOutcome.improved,
      recoveryTimeSec: 200,
      effectivenessPct: 78.0,
    ),
    InterventionEvent(
      id: 'mock-6',
      deviceId: 'fake-device-001',
      detectedAt: now.subtract(const Duration(days: 2, hours: 6)),
      detectionMarkers: ['motion_spike'],
      interventionType: 'vibration',
      modalities: ['vibration'],
      durationSec: 75,
      intensity: 45,
      outcomeStatus: InterventionOutcome.partial,
      recoveryTimeSec: 400,
      effectivenessPct: 55.0,
    ),
    InterventionEvent(
      id: 'mock-7',
      deviceId: 'fake-device-001',
      detectedAt: now.subtract(const Duration(days: 3, hours: 9)),
      detectionMarkers: ['emg_spike', 'gsr_elevation', 'hr_elevation'],
      interventionType: 'combined',
      modalities: ['pressure', 'vibration'],
      durationSec: 180,
      intensity: 80,
      outcomeStatus: InterventionOutcome.improved,
      recoveryTimeSec: 240,
      effectivenessPct: 88.0,
    ),
    InterventionEvent(
      id: 'mock-8',
      deviceId: 'fake-device-001',
      detectedAt: now.subtract(const Duration(days: 5, hours: 2)),
      detectionMarkers: ['hr_elevation'],
      interventionType: 'breathing',
      modalities: ['vibration'],
      durationSec: 200,
      intensity: 30,
      outcomeStatus: InterventionOutcome.improved,
      recoveryTimeSec: 180,
      effectivenessPct: 90.0,
    ),
    InterventionEvent(
      id: 'mock-9',
      deviceId: 'fake-device-001',
      detectedAt: now.subtract(const Duration(days: 6, hours: 12)),
      detectionMarkers: ['emg_spike'],
      interventionType: 'pressure',
      modalities: ['pressure'],
      durationSec: 90,
      intensity: 50,
      outcomeStatus: InterventionOutcome.noChange,
      recoveryTimeSec: 500,
      effectivenessPct: 25.0,
    ),
    InterventionEvent(
      id: 'mock-10',
      deviceId: 'fake-device-001',
      detectedAt: now.subtract(const Duration(days: 8, hours: 4)),
      detectionMarkers: ['gsr_elevation'],
      interventionType: 'vibration',
      modalities: ['vibration'],
      durationSec: 60,
      intensity: 35,
      outcomeStatus: InterventionOutcome.partial,
      recoveryTimeSec: 350,
      effectivenessPct: 50.0,
    ),
    InterventionEvent(
      id: 'mock-11',
      deviceId: 'fake-device-001',
      detectedAt: now.subtract(const Duration(days: 12, hours: 1)),
      detectionMarkers: ['emg_spike', 'hr_elevation'],
      interventionType: 'combined',
      modalities: ['pressure', 'vibration'],
      durationSec: 130,
      intensity: 60,
      outcomeStatus: InterventionOutcome.improved,
      recoveryTimeSec: 210,
      effectivenessPct: 82.0,
    ),
    InterventionEvent(
      id: 'mock-12',
      deviceId: 'fake-device-001',
      detectedAt: now.subtract(const Duration(days: 18, hours: 7)),
      detectionMarkers: ['motion_spike'],
      interventionType: 'vibration',
      modalities: ['vibration'],
      durationSec: 80,
      intensity: 40,
      outcomeStatus: InterventionOutcome.partial,
      recoveryTimeSec: 380,
      effectivenessPct: 58.0,
    ),
    InterventionEvent(
      id: 'mock-13',
      deviceId: 'fake-device-001',
      detectedAt: now.subtract(const Duration(days: 25, hours: 5)),
      detectionMarkers: ['emg_spike'],
      interventionType: 'pressure',
      modalities: ['pressure'],
      durationSec: 100,
      intensity: 55,
      outcomeStatus: InterventionOutcome.improved,
      recoveryTimeSec: 190,
      effectivenessPct: 75.0,
    ),
    InterventionEvent(
      id: 'mock-14',
      deviceId: 'fake-device-001',
      detectedAt: now.subtract(const Duration(days: 35, hours: 2)),
      detectionMarkers: ['gsr_elevation'],
      interventionType: 'breathing',
      modalities: ['vibration'],
      durationSec: 180,
      intensity: 25,
      outcomeStatus: InterventionOutcome.improved,
      recoveryTimeSec: 160,
      effectivenessPct: 85.0,
    ),
    InterventionEvent(
      id: 'mock-15',
      deviceId: 'fake-device-001',
      detectedAt: now.subtract(const Duration(days: 42, hours: 8)),
      detectionMarkers: ['emg_spike', 'gsr_elevation'],
      interventionType: 'pressure',
      modalities: ['pressure', 'vibration'],
      durationSec: 140,
      intensity: 65,
      outcomeStatus: InterventionOutcome.noChange,
      recoveryTimeSec: 550,
      effectivenessPct: 35.0,
    ),
  ];
}
