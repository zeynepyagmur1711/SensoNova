import 'package:flutter/material.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../domain/entities/regulation_state.dart';

// C3 SensorCard — stateless; values from parent widget
// Section 13: color + icon + text (no color-only information)
class SensorCard extends StatelessWidget {
  const SensorCard({
    super.key,
    required this.sensorType,
    required this.label,
    required this.currentValue,
    required this.unit,
    required this.status,
    this.baselineValue,
    this.deviation,
  });

  final String sensorType;
  final String label;
  final String currentValue;
  final String unit;
  final SensorStatus status;
  final String? baselineValue;
  final String? deviation;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final statusColor = _statusColor(status);
    final statusIcon = _statusIcon(status);
    final statusLabel = _statusLabel(status, l10n);

    return Semantics(
      label: '$label: $currentValue $unit — ${l10n.sensor_statusLabel}: $statusLabel',
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(statusIcon, color: statusColor, size: 16),
                  const SizedBox(width: 6),
                  Text(label, style: AppTextStyles.labelMedium.copyWith(color: AppColors.textSecondary)),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      statusLabel,
                      style: AppTextStyles.labelSmall.copyWith(color: statusColor),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    currentValue,
                    style: AppTextStyles.headlineMedium.copyWith(color: statusColor),
                  ),
                  const SizedBox(width: 4),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Text(unit, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
                  ),
                ],
              ),
              if (baselineValue != null || deviation != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (baselineValue != null)
                      Text(
                        'Ref: $baselineValue $unit',
                        style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary),
                      ),
                    if (deviation != null) ...[
                      const SizedBox(width: 12),
                      Text(
                        'Sapma: $deviation',
                        style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _statusColor(SensorStatus s) => switch (s) {
        SensorStatus.optimal => AppColors.regulated,
        SensorStatus.elevated => AppColors.mildElevated,
        SensorStatus.low => AppColors.info,
      };

  IconData _statusIcon(SensorStatus s) => switch (s) {
        SensorStatus.optimal => Icons.check_circle_outline,
        SensorStatus.elevated => Icons.warning_amber_outlined,
        SensorStatus.low => Icons.arrow_downward,
      };

  String _statusLabel(SensorStatus s, AppLocalizations l10n) => switch (s) {
        SensorStatus.optimal => l10n.sensor_optimal,
        SensorStatus.elevated => l10n.sensor_elevated,
        SensorStatus.low => l10n.sensor_low,
      };
}
