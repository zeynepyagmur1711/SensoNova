/// Notification preferences for the authenticated account.
class NotificationPrefs {
  const NotificationPrefs({
    this.email = true,
    this.push = true,
    this.alerts = true,
  });

  final bool email;
  final bool push;
  final bool alerts;

  NotificationPrefs copyWith({
    bool? email,
    bool? push,
    bool? alerts,
  }) {
    return NotificationPrefs(
      email: email ?? this.email,
      push: push ?? this.push,
      alerts: alerts ?? this.alerts,
    );
  }

  Map<String, dynamic> toJson() => {
        'email': email,
        'push': push,
        'alerts': alerts,
      };

  factory NotificationPrefs.fromJson(Map<String, dynamic> json) {
    return NotificationPrefs(
      email: json['email'] as bool? ?? true,
      push: json['push'] as bool? ?? true,
      alerts: json['alerts'] as bool? ?? true,
    );
  }
}
