import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../providers/intervention_log_provider.dart';
import '../../widgets/figma/figma_action_card.dart';
import '../../widgets/figma/figma_card.dart';
import '../../widgets/figma/figma_icon_container.dart';
import '../../widgets/figma/figma_screen_header.dart';
import '../../widgets/figma/figma_section_label.dart';

class SafetySupportScreen extends ConsumerStatefulWidget {
  const SafetySupportScreen({super.key});

  @override
  ConsumerState<SafetySupportScreen> createState() => _SafetySupportScreenState();
}

class _SafetySupportScreenState extends ConsumerState<SafetySupportScreen> {
  bool _helpSent = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FigmaScreenHeader(
            title: l10n.safety_title,
            subtitle: l10n.safety_subtitle,
            showBackButton: true,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildReassuranceCard(l10n),
                const SizedBox(height: 24),
                FigmaSectionLabel(l10n.safety_getHelp),
                const SizedBox(height: 12),
                _buildEmergencyButton(l10n),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FigmaActionCard(
                        icon: Icons.people_outline,
                        title: l10n.safety_notifyCaregiver,
                        subtitle: l10n.safety_notifyCaregiverDesc,
                        onTap: () => _showSent(l10n.safety_caregiverNotified),
                        iconColor: AppColors.supportActive,
                        iconBackgroundColor: AppColors.supportActive,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FigmaActionCard(
                        icon: Icons.medical_services_outlined,
                        title: l10n.safety_contactTherapist,
                        subtitle: l10n.safety_contactTherapistDesc,
                        onTap: () => _showSent(l10n.safety_therapistContacted),
                        iconColor: AppColors.gradientStart,
                        iconBackgroundColor: AppColors.gradientStart,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                FigmaSectionLabel(l10n.safety_deviceControls),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FigmaActionCard(
                        icon: Icons.stop_circle_outlined,
                        title: l10n.safety_stopInterventions,
                        subtitle: l10n.safety_stopInterventionsDesc,
                        onTap: () => _showSent(l10n.safety_interventionsStopped),
                        iconColor: AppColors.error,
                        iconBackgroundColor: AppColors.error,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FigmaActionCard(
                        icon: Icons.help_outline,
                        title: l10n.safety_troubleshootingTitle,
                        subtitle: l10n.safety_guidanceTitle,
                        onTap: () => _showTroubleshootingSheet(l10n),
                        iconColor: AppColors.mildElevated,
                        iconBackgroundColor: AppColors.mildElevated,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _buildCrisisResourcesCard(l10n),
                const SizedBox(height: 24),
                _buildSupportFooter(l10n),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReassuranceCard(AppLocalizations l10n) {
    return FigmaCard(
      backgroundColor: AppColors.gradientEnd.withValues(alpha: 0.05),
      borderColor: AppColors.gradientEnd.withValues(alpha: 0.2),
      child: Row(
        children: [
          const FigmaIconContainer(
            icon: Icons.shield_outlined,
            size: 48,
            iconSize: 26,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.safety_reassuranceTitle,
                  style: AppTextStyles.titleLarge.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.safety_reassuranceBody,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmergencyButton(AppLocalizations l10n) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            colors: [AppColors.mildElevated, AppColors.error],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.error.withValues(alpha: 0.25),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: () => _simulateEmergency(l10n),
            borderRadius: BorderRadius.circular(16),
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _helpSent ? Icons.check : Icons.emergency_outlined,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    _helpSent ? l10n.safety_helpSent : l10n.safety_needHelpNow,
                    style: AppTextStyles.labelLarge.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCrisisResourcesCard(AppLocalizations l10n) {
    return FigmaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.safety_crisisResources,
            style: AppTextStyles.titleLarge.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.safety_crisisDisclaimer,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          _buildResourceRow(
            Icons.local_hospital_outlined,
            l10n.safety_emergency,
            l10n.safety_emergencyNumber,
          ),
          const SizedBox(height: 12),
          _buildResourceRow(
            Icons.phone_in_talk_outlined,
            l10n.safety_crisisHelpline,
            l10n.safety_crisisNumber,
          ),
        ],
      ),
    );
  }

  Widget _buildResourceRow(IconData icon, String label, String value) {
    return Row(
      children: [
        FigmaIconContainer(icon: icon, color: AppColors.error),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                value,
                style: AppTextStyles.bodyLarge.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        FigmaIconContainer(
          icon: Icons.phone,
          color: AppColors.regulated,
          size: 36,
          iconSize: 18,
        ),
      ],
    );
  }

  Widget _buildSupportFooter(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.gradientEnd.withValues(alpha: 0.1),
            AppColors.supportActive.withValues(alpha: 0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.gradientEnd.withValues(alpha: 0.2),
        ),
      ),
      child: Text(
        l10n.safety_footer,
        style: AppTextStyles.bodyMedium.copyWith(
          color: AppColors.textSecondary,
          fontStyle: FontStyle.italic,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  void _showSent(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _showTroubleshootingSheet(AppLocalizations l10n) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.safety_troubleshootingTitle,
              style: AppTextStyles.titleLarge.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            _buildTip('1', l10n.safety_tip_1),
            const SizedBox(height: 12),
            _buildTip('2', l10n.safety_tip_2),
            const SizedBox(height: 12),
            _buildTip('3', l10n.safety_tip_3),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildTip(String number, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: AppColors.regulated.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: AppTextStyles.labelMedium.copyWith(
                color: AppColors.regulated,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _simulateEmergency(AppLocalizations l10n) async {
    await ref
        .read(interventionLogProvider.notifier)
        .logEmergency('fake-device-001');
    setState(() => _helpSent = true);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.support_emergencySent)),
      );
    }
  }
}
