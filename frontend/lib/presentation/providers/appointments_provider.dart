import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/appointment.dart';

/// Tab filter for the appointments screen.
enum AppointmentTab { upcoming, past }

final appointmentTabProvider = StateProvider<AppointmentTab>(
  (ref) => AppointmentTab.upcoming,
);

/// Mock appointments — real endpoint in M5 milestone.
final appointmentsProvider = FutureProvider<List<Appointment>>((ref) async {
  await Future.delayed(const Duration(milliseconds: 200));
  final now = DateTime.now();
  return [
    Appointment(
      id: 'appt-1',
      title: 'Terapi Seansı — Dr. Ayşe Yılmaz',
      startAt: now.add(const Duration(days: 1, hours: 2)),
      endAt: now.add(const Duration(days: 1, hours: 3)),
      isVirtual: true,
      locationOrLink: 'https://meet.example.com/abc123',
      notes: 'Son regülasyon verilerini değerlendireceğiz.',
    ),
    Appointment(
      id: 'appt-2',
      title: 'Aile Görüşmesi — Sena Kaya',
      startAt: now.add(const Duration(days: 4)),
      endAt: now.add(const Duration(days: 4, hours: 1)),
      isVirtual: false,
      locationOrLink: 'Klinik Merkez — Oda 302',
      notes: 'Bakım veren geri bildirimleri paylaşılacak.',
    ),
    Appointment(
      id: 'appt-3',
      title: 'Takip Seansı — Dr. Ayşe Yılmaz',
      startAt: now.subtract(const Duration(days: 3, hours: 2)),
      endAt: now.subtract(const Duration(days: 3, hours: 1)),
      isVirtual: true,
      locationOrLink: 'https://meet.example.com/xyz789',
      notes: 'İlerleme durumu gözden geçirildi.',
      isCompleted: true,
    ),
    Appointment(
      id: 'appt-4',
      title: 'Danışma — Mehmet Demir',
      startAt: now.subtract(const Duration(days: 8)),
      endAt: now.subtract(const Duration(days: 8, hours: -1)),
      isVirtual: false,
      locationOrLink: 'Klinik Merkez — Oda 205',
      isCompleted: true,
    ),
  ];
});

/// Filtered view of [appointmentsProvider].
final filteredAppointmentsProvider =
    FutureProvider<List<Appointment>>((ref) async {
  final all = await ref.watch(appointmentsProvider.future);
  final tab = ref.watch(appointmentTabProvider);

  switch (tab) {
    case AppointmentTab.upcoming:
      return all.where((a) => a.isUpcoming).toList();
    case AppointmentTab.past:
      return all.where((a) => !a.isUpcoming).toList();
  }
});
