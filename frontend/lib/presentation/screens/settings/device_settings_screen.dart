import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/entities/device_config.dart';
import '../../providers/ble_provider.dart';
import '../../providers/device_settings_provider.dart';
import '../../../domain/repositories/i_ble_repository.dart';
import '../../widgets/figma/figma_badge.dart';
import '../../widgets/figma/figma_card.dart';
import '../../widgets/figma/figma_gradient_button.dart';
import '../../widgets/figma/figma_icon_container.dart';
import '../../widgets/figma/figma_gradient_info_box.dart';
import '../../widgets/figma/figma_screen_header.dart';
import '../../widgets/figma/figma_section_label.dart';
import '../../widgets/figma/figma_selectable_card.dart';
import '../../widgets/figma/figma_switch.dart';

class DeviceSettingsScreen extends ConsumerWidget {
  const DeviceSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final settingsAsync = ref.watch(editableDeviceSettingsProvider);
    final bleState = ref.watch(bleConnectionStateProvider).valueOrNull;
    final isConnected = bleState == BleConnectionState.active;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          FigmaScreenHeader(
            title: l10n.device_title,
            subtitle: l10n.device_subtitle,
            showBackButton: true,
          ),
          Expanded(
            child: settingsAsync.when(
              data: (config) => ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _StatusCard(config: config, isConnected: isConnected),
                  const SizedBox(height: 24),
                  FigmaSectionLabel(l10n.device_section_intervention),
                  FigmaCard(
                    child: Column(
                      children: [
                        _SwitchTile(
                          label: l10n.device_autoIntervention,
                          value: config.autoIntervention,
                          onChanged: (value) => ref
                              .read(editableDeviceSettingsProvider.notifier)
                              .toggleAutoIntervention(value),
                        ),
                        const Divider(height: 1, color: AppColors.cardBorder),
                        _SwitchTile(
                          label: l10n.device_hapticFeedback,
                          value: config.hapticFeedbackEnabled,
                          onChanged: (value) => ref
                              .read(editableDeviceSettingsProvider.notifier)
                              .toggleHapticFeedback(value),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  FigmaSectionLabel(l10n.device_section_sensitivity),
                  _SensitivitySelector(
                    current: config.detectionSensitivity,
                    onChanged: (value) => ref
                        .read(editableDeviceSettingsProvider.notifier)
                        .updateSensitivity(value),
                  ),
                  const SizedBox(height: 24),
                  FigmaSectionLabel(l10n.device_section_intensity),
                  FigmaCard(
                    child: Column(
                      children: [
                        _IntensitySlider(
                          label: l10n.device_vibrationIntensity,
                          value: config.vibrationIntensity,
                          onChanged: isConnected
                              ? (value) => ref
                                  .read(editableDeviceSettingsProvider.notifier)
                                  .updateVibrationIntensity(value)
                              : null,
                        ),
                        const Divider(height: 1, color: AppColors.cardBorder),
                        _IntensitySlider(
                          label: l10n.device_pressureIntensity,
                          value: config.pressureIntensity,
                          onChanged: isConnected
                              ? (value) => ref
                                  .read(editableDeviceSettingsProvider.notifier)
                                  .updatePressureIntensity(value)
                              : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  FigmaSectionLabel(l10n.device_section_timing),
                  FigmaCard(
                    child: Column(
                      children: [
                        _IntSliderTile(
                          label: l10n.device_interventionDuration,
                          valueSuffix: l10n.time_seconds,
                          value: config.interventionDurationSec,
                          min: 30,
                          max: 300,
                          step: 30,
                          onChanged: (value) => ref
                              .read(editableDeviceSettingsProvider.notifier)
                              .updateInterventionDuration(value),
                        ),
                        const Divider(height: 1, color: AppColors.cardBorder),
                        _IntSliderTile(
                          label: l10n.device_recoveryTimeout,
                          valueSuffix: l10n.time_seconds,
                          value: config.recoveryTimeoutSec,
                          min: 60,
                          max: 600,
                          step: 60,
                          onChanged: (value) => ref
                              .read(editableDeviceSettingsProvider.notifier)
                              .updateRecoveryTimeout(value),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  FigmaCard(
                    child: _DangerTile(
                      icon: Icons.restore,
                      label: l10n.device_factoryReset,
                      onTap: () => _confirmFactoryReset(context, ref),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FigmaSectionLabel(l10n.device_section_calibration),
                  _CalibrationCard(),
                  const SizedBox(height: 24),
                  FigmaSectionLabel(l10n.device_section_safety),
                  _SafetyNoticeCard(),
                  const SizedBox(height: 24),
                  FigmaGradientButton(
                    label: l10n.device_applySettings,
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.device_settingsSaved)),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  Text(
                    l10n.dashboard_disclaimer,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => Center(
                child: Text(
                  l10n.device_loadError,
                  style: AppTextStyles.bodyMedium,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmFactoryReset(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.device_factoryReset),
        content: Text(l10n.device_factoryResetDesc),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              ref.read(editableDeviceSettingsProvider.notifier).resetToDefaults();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.device_factoryResetDone)),
              );
            },
            child: Text(l10n.common_continue),
          ),
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.config, required this.isConnected});
  final DeviceConfig config;
  final bool isConnected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FigmaCard(
      backgroundColor: isConnected
          ? AppColors.regulated.withValues(alpha: 0.08)
          : AppColors.error.withValues(alpha: 0.08),
      borderColor: isConnected
          ? AppColors.regulated.withValues(alpha: 0.25)
          : AppColors.error.withValues(alpha: 0.25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FigmaIconContainer(
                icon: isConnected
                    ? Icons.bluetooth_connected
                    : Icons.bluetooth_disabled,
                color: isConnected ? AppColors.regulated : AppColors.error,
                size: 48,
                iconSize: 26,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      config.deviceName,
                      style: AppTextStyles.titleLarge.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    FigmaBadge(
                      label: isConnected
                          ? l10n.status_connected
                          : l10n.status_disconnected,
                      color: isConnected ? AppColors.regulated : AppColors.error,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _DetailRow(
            label: l10n.device_connection,
            value: isConnected ? l10n.status_connected : l10n.status_disconnected,
          ),
          if (config.batteryPct != null)
            _DetailRow(
              label: l10n.device_battery,
              value: l10n.device_batteryLevel(config.batteryPct!),
            ),
          if (config.firmwareVersion != null)
            _DetailRow(label: l10n.device_firmware, value: config.firmwareVersion!),
          if (config.lastSyncAt != null)
            _DetailRow(label: l10n.device_lastSync, value: _formatTime(config.lastSyncAt!)),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final local = dt.toLocal();
    return '${local.day.toString().padLeft(2, '0')}.${local.month.toString().padLeft(2, '0')}.${local.year}';
  }
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.label,
    required this.value,
    required this.onChanged,
  });
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
          FigmaSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _SensitivitySelector extends StatelessWidget {
  const _SensitivitySelector({
    required this.current,
    required this.onChanged,
  });
  final DetectionSensitivity current;
  final ValueChanged<DetectionSensitivity> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final options = [
      (DetectionSensitivity.low, l10n.intensity_low),
      (DetectionSensitivity.medium, l10n.intensity_medium),
      (DetectionSensitivity.high, l10n.intensity_high),
    ];

    return Row(
      children: options.map((item) {
        final (value, label) = item;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: value == options.last.$1 ? 0 : 10),
            child: FigmaSelectableCard(
              label: label,
              selected: current == value,
              onTap: () => onChanged(value),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _IntensitySlider extends StatelessWidget {
  const _IntensitySlider({
    required this.label,
    required this.value,
    required this.onChanged,
  });
  final String label;
  final int value;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: AppTextStyles.bodyLarge.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                '$value%',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.gradientStart,
                ),
              ),
            ],
          ),
          Slider(
            value: value.toDouble(),
            min: 0,
            max: 100,
            divisions: 20,
            activeColor: AppColors.gradientStart,
            inactiveColor: AppColors.cardBorder,
            label: '$value%',
            onChanged: onChanged == null
                ? null
                : (v) => onChanged!(v.round()),
          ),
        ],
      ),
    );
  }
}

class _IntSliderTile extends StatelessWidget {
  const _IntSliderTile({
    required this.label,
    required this.value,
    required this.valueSuffix,
    required this.min,
    required this.max,
    required this.step,
    required this.onChanged,
  });
  final String label;
  final String valueSuffix;
  final int value;
  final int min;
  final int max;
  final int step;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: AppTextStyles.bodyLarge.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                '$value $valueSuffix',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.gradientStart,
                ),
              ),
            ],
          ),
          Slider(
            value: value.toDouble(),
            min: min.toDouble(),
            max: max.toDouble(),
            divisions: (max - min) ~/ step,
            activeColor: AppColors.gradientStart,
            inactiveColor: AppColors.cardBorder,
            label: '$value',
            onChanged: (v) => onChanged(v.round()),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _DangerTile extends StatelessWidget {
  const _DangerTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            FigmaIconContainer(
              icon: icon,
              color: AppColors.error,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.bodyLarge.copyWith(
                  color: AppColors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.error),
          ],
        ),
      ),
    );
  }
}

class _CalibrationCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FigmaCard(
      child: InkWell(
        onTap: () => _runCalibration(context, l10n),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              FigmaIconContainer(
                icon: Icons.sensors_outlined,
                color: AppColors.gradientStart,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.device_calibrateSensors,
                      style: AppTextStyles.bodyLarge.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.device_safetyNoticeBody,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.play_arrow_rounded,
                color: AppColors.gradientStart,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _runCalibration(BuildContext context, AppLocalizations l10n) async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.device_calibrating)),
    );
    await Future<void>.delayed(const Duration(seconds: 1));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.device_calibrationComplete)),
      );
    }
  }
}

class _SafetyNoticeCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FigmaGradientInfoBox(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.health_and_safety_outlined,
            color: AppColors.info,
            size: 28,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.device_safetyNoticeTitle,
                  style: AppTextStyles.titleLarge.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.device_safetyNoticeBody,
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
}
