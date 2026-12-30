/// Caregiver-managed child profile (MVP supports a single child).
class ChildProfile {
  const ChildProfile({
    this.id,
    required this.name,
    this.birthDate,
    this.notes,
  });

  final String? id;
  final String name;
  final DateTime? birthDate;
  final String? notes;

  ChildProfile copyWith({
    String? id,
    String? name,
    DateTime? birthDate,
    String? notes,
  }) {
    return ChildProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      birthDate: birthDate ?? this.birthDate,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'birthDate': birthDate?.toIso8601String(),
        'notes': notes,
      };

  factory ChildProfile.fromJson(Map<String, dynamic> json) {
    return ChildProfile(
      id: json['id'] as String?,
      name: json['name'] as String,
      birthDate: json['birthDate'] == null
          ? null
          : DateTime.tryParse(json['birthDate'] as String),
      notes: json['notes'] as String?,
    );
  }
}
