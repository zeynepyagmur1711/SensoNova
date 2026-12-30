import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/repositories/i_ble_repository.dart';
import '../../providers/ble_provider.dart';
import '../../providers/sensor_provider.dart';
import '../../widgets/figma/figma_card.dart';
import '../../widgets/figma/figma_icon_container.dart';
import '../../widgets/figma/figma_screen_header.dart';

class SensorMonitoringScreen extends ConsumerWidget {
  const SensorMonitoringScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final reading = ref.watch(latestSensorReadingProvider);
    final bleState = ref.watch(bleConnectionStateProvider).valueOrNull;
    final isConnected = bleState == BleConnectionState.active;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          FigmaScreenHeader(
            title: l10n.sensors_title,
            subtitle: l10n.sensors_subtitle,
            showBackButton: true,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _ConnectionStatusBar(
                  isConnected: isConnected,
                  l10n: l10n,
                ),
                const SizedBox(height: 20),
                _SensorCard(
                  icon: Icons.electric_bolt_outlined,
                  label: l10n.sensors_emg,
                  value: '${reading?.emgRms.toStringAsFixed(0) ?? '--'} µV',
                  baseline: '30 µV',
                  deviation: _deviation(reading?.emgRms, 30),
                  color: AppColors.gradientStart,
                ),
                const SizedBox(height: 12),
                _SensorCard(
                  icon: Icons.favorite_border_outlined,
                  label: l10n.sensors_heartRate,
                  value: '${reading?.hr ?? '--'} bpm',
                  baseline: '72 bpm',
                  deviation: _deviation(reading?.hr.toDouble(), 72),
                  color: AppColors.error,
                ),
                const SizedBox(height: 12),
                _SensorCard(
                  icon: Icons.directions_run_outlined,
                  label: l10n.sensors_motion,
                  value: '${((reading?.imuActivity ?? 0) * 100).round()}%',
                  baseline: '15%',
                  deviation: _deviation((reading?.imuActivity ?? 0) * 100, 15),
                  color: AppColors.supportActive,
                ),
                const SizedBox(height: 12),
                _SensorCard(
                  icon: Icons.water_drop_outlined,
                  label: l10n.sensors_eda,
                  value: '${reading?.gsrScl.toStringAsFixed(1) ?? '--'} µS',
                  baseline: '4.2 µS',
                  deviation: _deviation(reading?.gsrScl, 4.2),
                  color: AppColors.mildElevated,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _deviation(double? current, double baseline) {
    if (current == null) return '--';
    final pct = ((current - baseline) / baseline * 100).round();
    final sign = pct >= 0 ? '+' : '';
    return '$sign$pct%';
  }
}

class _ConnectionStatusBar extends StatelessWidget {
  const _ConnectionStatusBar({
    required this.isConnected,
    required this.l10n,
  });

  final bool isConnected;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final color = isConnected ? AppColors.regulated : AppColors.error;
    return FigmaCard(
      backgroundColor: color.withValues(alpha: 0.08),
      borderColor: color.withValues(alpha: 0.25),
      child: Row(
        children: [
          FigmaIconContainer(
            icon: isConnected ? Icons.bluetooth_connected : Icons.bluetooth_disabled,
            color: color,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              isConnected ? l10n.status_connected : l10n.status_disconnected,
              style: AppTextStyles.bodyLarge.copyWith(
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SensorCard extends StatelessWidget {
  const _SensorCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.baseline,
    required this.deviation,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final String baseline;
  final String deviation;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return FigmaCard(
      child: Row(
        children: [
          FigmaIconContainer(icon: icon, color: color, size: 48, iconSize: 24),
          const SizedBox(width: 16),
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
                const SizedBox(height: 2),
                Text(
                  value,
                  style: AppTextStyles.titleLarge.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${l10n(context).sensors_baseline}: $baseline',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${l10n(context).sensors_deviation}: $deviation',
                style: AppTextStyles.bodySmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  AppLocalizations l10n(BuildContext context) =>
      AppLocalizations.of(context)!;
}
