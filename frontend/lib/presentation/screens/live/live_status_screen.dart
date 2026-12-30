import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/entities/regulation_state.dart';
import '../../../domain/entities/sensor_reading.dart';
import '../../../domain/repositories/i_ble_repository.dart';
import '../../providers/ble_provider.dart';
import '../../providers/sensor_provider.dart';
import '../../widgets/figma/figma_card.dart';
import '../../widgets/figma/figma_gradient_button.dart';
import '../../widgets/figma/figma_screen_header.dart';

class LiveStatusScreen extends ConsumerWidget {
  const LiveStatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final regulationState = ref.watch(regulationStateProvider);
    final reading = ref.watch(latestSensorReadingProvider);
    final bleState = ref.watch(bleConnectionStateProvider).valueOrNull;
    final isConnected = bleState == BleConnectionState.active;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          FigmaScreenHeader(
            title: l10n.live_title,
            subtitle: l10n.live_subtitle,
            showBackButton: true,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _RegulationStatusCard(
                  state: regulationState,
                  reading: reading,
                  isConnected: isConnected,
                  l10n: l10n,
                ),
                const SizedBox(height: 20),
                _MetricsCard(reading: reading, l10n: l10n),
                const SizedBox(height: 20),
                _SupportCard(
                  state: regulationState,
                  l10n: l10n,
                ),
                const SizedBox(height: 24),
                FigmaGradientButton(
                  label: l10n.profile_requestSupport,
                  icon: Icons.favorite,
                  onPressed: () => context.push('/support'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RegulationStatusCard extends StatelessWidget {
  const _RegulationStatusCard({
    required this.state,
    required this.reading,
    required this.isConnected,
    required this.l10n,
  });

  final RegulationState state;
  final SensorReading? reading;
  final bool isConnected;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final effectiveState = isConnected ? state : RegulationState.noDevice;
    final color = effectiveState.color;
    final icon = effectiveState.icon;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color,
            color.withValues(alpha: 0.7),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white, size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _stateLabel(effectiveState, l10n),
                      style: AppTextStyles.headlineLarge.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      _stateMessage(effectiveState, l10n),
                      style: AppTextStyles.bodySmall.copyWith(
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (reading != null && isConnected) ...[
            const SizedBox(height: 20),
            Divider(color: Colors.white.withValues(alpha: 0.2), height: 1),
            const SizedBox(height: 16),
            Row(
              children: [
                _QuickMetric(
                  label: l10n.sensor_emg,
                  value: '${reading!.emgRms.toStringAsFixed(0)} µV',
                ),
                _QuickMetric(
                  label: l10n.sensor_heartRate,
                  value: '${reading!.hr} bpm',
                ),
                _QuickMetric(
                  label: l10n.sensor_motion,
                  value: reading!.imuActivity < 0.3
                      ? l10n.motion_low
                      : reading!.imuActivity < 0.7
                          ? l10n.motion_moderate
                          : l10n.motion_high,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _stateLabel(RegulationState s, AppLocalizations l10n) => switch (s) {
        RegulationState.stable => l10n.regulation_stable,
        RegulationState.mildDysregulation => l10n.regulation_mildDysregulation,
        RegulationState.highRisk => l10n.regulation_highRisk,
        RegulationState.interventionActive => l10n.regulation_interventionActive,
        RegulationState.noDevice => l10n.regulation_noDevice,
      };

  String _stateMessage(RegulationState s, AppLocalizations l10n) => switch (s) {
        RegulationState.stable => l10n.regulation_stable_msg,
        RegulationState.mildDysregulation => l10n.regulation_mild_msg,
        RegulationState.highRisk => l10n.regulation_high_msg,
        RegulationState.interventionActive => l10n.regulation_active_msg,
        RegulationState.noDevice => l10n.regulation_noDevice_msg,
      };
}

class _QuickMetric extends StatelessWidget {
  const _QuickMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(
              color: Colors.white.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTextStyles.titleSmall.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricsCard extends StatelessWidget {
  const _MetricsCard({required this.reading, required this.l10n});

  final SensorReading? reading;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final metrics = [
      (l10n.sensors_emg, '${reading?.emgRms.toStringAsFixed(0) ?? '--'} µV'),
      (l10n.sensors_heartRate, '${reading?.hr ?? '--'} bpm'),
      (l10n.sensors_motion, '${((reading?.imuActivity ?? 0) * 100).round()}%'),
      (l10n.sensors_eda, '${reading?.gsrScl.toStringAsFixed(1) ?? '--'} µS'),
      (l10n.sensor_baseline, '30 µV'),
      (l10n.sensors_deviation, '${(reading?.stressScore ?? 0 * 100).round()}%'),
    ];

    return FigmaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.live_metrics,
            style: AppTextStyles.titleLarge.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: metrics.map((m) {
              return _MetricChip(label: m.$1, value: m.$2);
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: AppTextStyles.titleSmall.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.gradientStart,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SupportCard extends StatelessWidget {
  const _SupportCard({required this.state, required this.l10n});

  final RegulationState state;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final showSupport = state == RegulationState.mildDysregulation ||
        state == RegulationState.highRisk ||
        state == RegulationState.interventionActive;

    return FigmaCard(
      backgroundColor: showSupport
          ? AppColors.supportActive.withValues(alpha: 0.08)
          : AppColors.surface,
      borderColor: showSupport
          ? AppColors.supportActive.withValues(alpha: 0.25)
          : AppColors.cardBorder,
      child: Row(
        children: [
          Icon(
            showSupport ? Icons.bolt : Icons.info_outline,
            color: showSupport ? AppColors.supportActive : AppColors.textSecondary,
            size: 28,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  showSupport ? l10n.live_interventionActive : l10n.dashboard_stable,
                  style: AppTextStyles.bodyLarge.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  showSupport
                      ? l10n.regulation_active_msg
                      : l10n.regulation_stable_msg,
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
