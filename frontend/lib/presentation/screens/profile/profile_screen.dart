import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/entities/user_role.dart';
import '../../../domain/repositories/i_ble_repository.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ble_provider.dart';
import '../../widgets/figma/figma_card.dart';
import '../../widgets/figma/figma_screen_header.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final userAsync = ref.watch(currentUserProvider);
    final bleState = ref.watch(bleConnectionStateProvider).valueOrNull;
    final isConnected = bleState == BleConnectionState.active;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        top: false,
        child: userAsync.when(
          data: (user) {
            if (user == null) {
              return Center(child: Text(l10n.profile_loadError));
            }
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
              children: [
                FigmaScreenHeader(
                  title: l10n.profile_viewTitle,
                  subtitle: l10n.profile_subtitle,
                  height: 130,
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.notifications_outlined,
                      color: Colors.white,
                    ),
                    tooltip: l10n.notifications_title,
                    onPressed: () => context.push('/notifications'),
                  ),
                ),
                const SizedBox(height: 16),
                _UserProfileCard(user: user),
                const SizedBox(height: 16),
                _GradientActionTile(
                  title: l10n.profile_requestSupport,
                  subtitle: l10n.profile_requestSupportDesc,
                  icon: Icons.favorite,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4A7C9E), Color(0xFF6BB6A0)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  onTap: () => context.push('/support'),
                ),
                const SizedBox(height: 12),
                _GradientActionTile(
                  title: l10n.profile_safetySupport,
                  subtitle: l10n.profile_safetySupportDesc,
                  icon: Icons.shield,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6BB6A0), Color(0xFF4A7C9E)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  onTap: () => context.push('/safety'),
                ),
                const SizedBox(height: 12),
                _ActionTile(
                  title: l10n.profile_notifications,
                  subtitle: l10n.profile_notificationsDesc(3),
                  icon: Icons.notifications_outlined,
                  iconColor: const Color(0xFF4A7C9E),
                  onTap: () => context.push('/notifications'),
                ),
                const SizedBox(height: 12),
                _ActionTile(
                  title: l10n.profile_messages,
                  subtitle: l10n.profile_messagesDesc,
                  icon: Icons.message_outlined,
                  iconColor: const Color(0xFF9B89C9),
                  onTap: () => context.push('/messages'),
                ),
                const SizedBox(height: 12),
                _ActionTile(
                  title: l10n.profile_appointments,
                  subtitle: l10n.profile_appointmentsDesc('Mon, Apr 14 at 2:00 PM'),
                  icon: Icons.calendar_today_outlined,
                  iconColor: const Color(0xFF9B89C9),
                  onTap: () => context.push('/appointments'),
                ),
                const SizedBox(height: 12),
                _ActionTile(
                  title: l10n.profile_deviceConnection,
                  subtitle: isConnected
                      ? '${l10n.profile_deviceConnectionDesc} ${l10n.profile_deviceName}'
                      : l10n.status_disconnected,
                  icon: Icons.bluetooth_outlined,
                  iconColor: AppColors.regulated,
                  onTap: () => context.push('/settings/pair'),
                ),
                const SizedBox(height: 12),
                _ActionTile(
                  title: l10n.profile_deviceSettings,
                  subtitle: l10n.profile_deviceSettingsDesc,
                  icon: Icons.smartphone_outlined,
                  iconColor: const Color(0xFF4A7C9E),
                  onTap: () => context.push('/settings/device'),
                ),
                const SizedBox(height: 12),
                _ActionTile(
                  title: l10n.profile_sensorMonitoring,
                  subtitle: l10n.profile_sensorMonitoringDesc,
                  icon: Icons.monitor_heart_outlined,
                  iconColor: AppColors.mildElevated,
                  onTap: () => context.push('/sensors'),
                ),
                const SizedBox(height: 12),
                _ActionTile(
                  title: l10n.profile_progressTracking,
                  subtitle: l10n.profile_progressTrackingDesc,
                  icon: Icons.trending_up_outlined,
                  iconColor: AppColors.regulated,
                  onTap: () => context.push('/progress'),
                ),
                const SizedBox(height: 12),
                _DeviceSettingsSummary(l10n: l10n),
                const SizedBox(height: 12),
                _ActionTile(
                  title: l10n.profile_baselineCollection,
                  subtitle: l10n.profile_baselineProgress(2, 3),
                  icon: Icons.bar_chart_outlined,
                  iconColor: AppColors.textSecondary,
                  onTap: () {},
                ),
                const SizedBox(height: 12),
                _ActionTile(
                  title: l10n.settings_title,
                  subtitle: l10n.settings_subtitle,
                  icon: Icons.settings_outlined,
                  iconColor: AppColors.textSecondary,
                  onTap: () => context.push('/settings'),
                ),
                const SizedBox(height: 12),
                _CaregiverAccessCard(l10n: l10n),
                const SizedBox(height: 24),
                Text(
                  l10n.dashboard_disclaimer,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => Center(child: Text(l10n.profile_loadError)),
        ),
      ),
    );
  }
}

class _UserProfileCard extends StatelessWidget {
  const _UserProfileCard({required this.user});
  final dynamic user;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return InkWell(
      onTap: () => context.push('/profile/edit'),
      borderRadius: BorderRadius.circular(20),
      child: FigmaCard(
        padding: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.gradientStart, AppColors.gradientEnd],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.gradientStart.withValues(alpha: 0.25),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.person,
                  size: 32,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.fullName,
                      style: AppTextStyles.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_roleLabel(context)} ${l10n.profile_patientMode}',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }

  String _roleLabel(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    switch (user.role as UserRole) {
      case UserRole.patient:
        return l10n.auth_role_patient;
      case UserRole.caregiver:
        return l10n.auth_role_caregiver;
      case UserRole.therapist:
        return l10n.auth_role_therapist;
    }
  }
}

class _GradientActionTile extends StatelessWidget {
  const _GradientActionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.onTap,
  });
  final String title;
  final String subtitle;
  final IconData icon;
  final Gradient gradient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF4A7C9E).withValues(alpha: 0.15),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: AppTextStyles.titleMedium.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  color: Colors.white,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(icon, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Text(
                  subtitle,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.onTap,
  });
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: FigmaCard(
        padding: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(icon, color: iconColor, size: 22),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.bodyLarge.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class _DeviceSettingsSummary extends StatelessWidget {
  const _DeviceSettingsSummary({required this.l10n});
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final items = [
      (l10n.device_autoIntervention, l10n.common_on),
      (l10n.device_sensitivity, l10n.intensity_medium),
      (l10n.settings_alertNotifications, l10n.common_enabled),
    ];

    return FigmaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.profile_deviceSettings,
            style: AppTextStyles.titleMedium,
          ),
          const SizedBox(height: 12),
          ...items.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    item.$1,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    item.$2,
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _CaregiverAccessCard extends StatelessWidget {
  const _CaregiverAccessCard({required this.l10n});
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return FigmaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.profile_caregiverAccess,
            style: AppTextStyles.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.profile_caregiverAccessDesc,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {},
              child: Text(l10n.profile_manageAccess),
            ),
          ),
        ],
      ),
    );
  }
}
