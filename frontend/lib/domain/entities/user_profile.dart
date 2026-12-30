import 'notification_prefs.dart';
import 'user_role.dart';

/// Authenticated user's profile information.
class UserProfile {
  const UserProfile({
    required this.id,
    required this.email,
    required this.fullName,
    this.phone,
    required this.role,
    this.languagePref = 'en',
    this.notificationPrefs = const NotificationPrefs(),
    this.ageGroup,
    this.usageGoal,
    this.sensoryPreferences = const <String>[],
    required this.createdAt,
  });

  final String id;
  final String email;
  final String fullName;
  final String? phone;
  final UserRole role;
  final String languagePref;
  final NotificationPrefs notificationPrefs;
  final String? ageGroup;
  final String? usageGoal;
  final List<String> sensoryPreferences;
  final DateTime createdAt;

  UserProfile copyWith({
    String? id,
    String? email,
    String? fullName,
    String? phone,
    UserRole? role,
    String? languagePref,
    NotificationPrefs? notificationPrefs,
    String? ageGroup,
    String? usageGoal,
    List<String>? sensoryPreferences,
    DateTime? createdAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      languagePref: languagePref ?? this.languagePref,
      notificationPrefs: notificationPrefs ?? this.notificationPrefs,
      ageGroup: ageGroup ?? this.ageGroup,
      usageGoal: usageGoal ?? this.usageGoal,
      sensoryPreferences: sensoryPreferences ?? this.sensoryPreferences,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'fullName': fullName,
        'phone': phone,
        'role': role.name,
        'languagePref': languagePref,
        'notificationPrefs': notificationPrefs.toJson(),
        'ageGroup': ageGroup,
        'usageGoal': usageGoal,
        'sensoryPreferences': sensoryPreferences,
        'createdAt': createdAt.toIso8601String(),
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      email: json['email'] as String,
      fullName: json['fullName'] as String,
      phone: json['phone'] as String?,
      role: UserRole.values.firstWhere(
        (r) => r.name == json['role'],
        orElse: () => UserRole.patient,
      ),
      languagePref: json['languagePref'] as String? ?? 'en',
      notificationPrefs: json['notificationPrefs'] == null
          ? const NotificationPrefs()
          : NotificationPrefs.fromJson(
              json['notificationPrefs'] as Map<String, dynamic>),
      ageGroup: json['ageGroup'] as String?,
      usageGoal: json['usageGoal'] as String?,
      sensoryPreferences: (json['sensoryPreferences'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const <String>[],
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
