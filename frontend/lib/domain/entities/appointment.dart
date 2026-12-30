/// A therapy / consultation appointment.
class Appointment {
  const Appointment({
    required this.id,
    required this.title,
    required this.startAt,
    required this.endAt,
    required this.isVirtual,
    this.locationOrLink,
    this.notes,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final DateTime startAt;
  final DateTime endAt;
  final bool isVirtual;
  final String? locationOrLink;
  final String? notes;
  final bool isCompleted;

  bool get isUpcoming => endAt.isAfter(DateTime.now());
}
