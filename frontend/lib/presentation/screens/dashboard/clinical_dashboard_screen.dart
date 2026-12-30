import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/ble_provider.dart';
import '../../providers/sensor_provider.dart';
import '../../providers/intervention_history_provider.dart';
import '../../widgets/status_banner.dart';
import '../../widgets/figma/figma_screen_header.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/entities/regulation_state.dart';
import '../../../domain/entities/sensor_reading.dart';
import '../../../domain/entities/intervention_event.dart';
import '../../../domain/repositories/i_ble_repository.dart';

// B2 ClinicalDashboard — M1 milestone — Figma: ClinicalDashboardTR
// Clinical language: Section 2.1 — no "tanı/kriz/tedavi"
class ClinicalDashboardScreen extends ConsumerWidget {
  const ClinicalDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final regulationState = ref.watch(regulationStateProvider);
    final latestReading = ref.watch(latestSensorReadingProvider);
    final bleState = ref.watch(bleConnectionStateProvider).valueOrNull;
    final interventionHistory = ref.watch(interventionHistoryProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const _DashboardHeader(),
          _ManageDeviceLink(),
          const StatusBanner(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => ref.invalidate(interventionHistoryProvider),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
                children: [
                  RegulationStatusCard(state: regulationState, reading: latestReading),
                  const SizedBox(height: 16),
                  AiInsightCard(state: regulationState, reading: latestReading),
                  const SizedBox(height: 16),
                  interventionHistory.when(
                    data: (history) => LastInterventionCard(history: history),
                    loading: () => const _LoadingCard(),
                    error: (_, __) => const _ErrorCard(),
                  ),
                  const SizedBox(height: 16),
                  DeviceStatusCard(bleState: bleState, reading: latestReading),
                  const SizedBox(height: 16),
                  const QuickActionsSection(),
                  const SizedBox(height: 16),
                  const _DisclaimerFooter(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Gradient Header ───────────────────────────────────────────────────────────
class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FigmaScreenHeader(
      title: l10n.dashboard_homeTitle,
      subtitle: l10n.dashboard_homeSubtitle,
      height: 140,
      trailing: IconButton(
        icon: const Icon(Icons.notifications_outlined, color: Colors.white),
        tooltip: l10n.notifications_title,
        onPressed: () => context.push('/notifications'),
      ),
    );
  }
}

class _ManageDeviceLink extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton.icon(
            onPressed: () => context.push('/settings/device'),
            icon: const Icon(Icons.watch_outlined, size: 18),
            label: Text(l10n.dashboard_manageDevice),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.gradientStart,
              textStyle: AppTextStyles.labelLarge.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── RegulationStatusCard ──────────────────────────────────────────────────────
class RegulationStatusCard extends StatelessWidget {
  const RegulationStatusCard({super.key, required this.state, this.reading});
  final RegulationState state;
  final SensorReading? reading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final confidence = _confidence(state, reading);
    final gradient = _gradient(state);
    final stateLabel = _stateLabel(state, l10n);

    return Semantics(
      label: '${l10n.regulation_statusPrefix}: $stateLabel',
      child: Container(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: state.color.withValues(alpha: 0.35),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(state.icon, color: Colors.white, size: 32),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              stateLabel,
                              style: AppTextStyles.headlineLarge.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              _stateMessage(state, l10n),
                              style: AppTextStyles.bodySmall.copyWith(
                                color: Colors.white.withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '$confidence%',
                      style: AppTextStyles.displayMedium.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      l10n.dashboard_confidence,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: confidence / 100),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOut,
              builder: (_, value, __) => ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  valueColor: const AlwaysStoppedAnimation(Colors.white),
                ),
              ),
            ),
            if (reading != null) ...[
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
      ),
    );
  }

  LinearGradient _gradient(RegulationState s) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: switch (s) {
          RegulationState.stable => [AppColors.regulated, const Color(0xFF7FA3BC)],
          RegulationState.mildDysregulation => [AppColors.mildElevated, const Color(0xFFE8956F)],
          RegulationState.highRisk => [AppColors.highActivation, AppColors.mildElevated],
          RegulationState.interventionActive => [AppColors.supportActive, const Color(0xFFA8C5DA)],
          RegulationState.noDevice => [AppColors.noDevice, const Color(0xFFAAAAAA)],
        },
      );

  int _confidence(RegulationState s, SensorReading? r) {
    if (r == null) return 0;
    return switch (s) {
      RegulationState.stable => ((1 - r.stressScore) * 100).round().clamp(0, 100),
      RegulationState.mildDysregulation ||
      RegulationState.highRisk =>
        (r.stressScore * 100).round().clamp(0, 100),
      RegulationState.interventionActive => 92,
      RegulationState.noDevice => 0,
    };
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

// ── AiInsightCard ─────────────────────────────────────────────────────────────
class AiInsightCard extends StatelessWidget {
  const AiInsightCard({super.key, required this.state, this.reading});
  final RegulationState state;
  final SensorReading? reading;

  static const _blue = Color(0xFF4A7C9E);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _blue.withValues(alpha: 0.2), width: 2),
      ),
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _blue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.psychology_outlined, color: _blue, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(l10n.insight_title, style: AppTextStyles.titleSmall),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: _blue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        l10n.insight_realtime,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: _blue,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _mainMessage(l10n),
                  style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 4),
                Text(
                  _detailMessage(l10n),
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _mainMessage(AppLocalizations l10n) {
    if (reading == null) return l10n.insight_waiting;
    return switch (state) {
      RegulationState.stable => l10n.insight_stable_main,
      RegulationState.mildDysregulation => l10n.insight_mild_main,
      RegulationState.highRisk => l10n.insight_high_main,
      RegulationState.interventionActive => l10n.insight_active_main,
      RegulationState.noDevice => l10n.insight_noDevice_main,
    };
  }

  String _detailMessage(AppLocalizations l10n) {
    if (reading == null) return l10n.insight_waiting_detail;
    return switch (state) {
      RegulationState.stable => l10n.insight_stable_detail,
      RegulationState.mildDysregulation => l10n.insight_mild_detail,
      RegulationState.highRisk => l10n.insight_high_detail,
      RegulationState.interventionActive => l10n.insight_active_detail,
      RegulationState.noDevice => l10n.insight_noDevice_detail,
    };
  }
}

// ── LastInterventionCard ──────────────────────────────────────────────────────
class LastInterventionCard extends StatelessWidget {
  const LastInterventionCard({super.key, required this.history});
  final List<InterventionEvent> history;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (history.isEmpty) {
      return Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.cardBorder),
        ),
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            const Icon(Icons.history, color: AppColors.textSecondary, size: 20),
            const SizedBox(width: 10),
            Text(
              l10n.intervention_noRecord,
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }

    final last = history.first;
    final timeAgo = _formatTimeAgo(last.detectedAt, l10n);
    final outcomeColor = switch (last.outcomeStatus) {
      InterventionOutcome.improved => AppColors.regulated,
      InterventionOutcome.partial => AppColors.mildElevated,
      InterventionOutcome.noChange => AppColors.noDevice,
      null => AppColors.textSecondary,
    };
    final outcomeLabel = switch (last.outcomeStatus) {
      InterventionOutcome.improved => l10n.intervention_improved,
      InterventionOutcome.partial => l10n.intervention_partial,
      InterventionOutcome.noChange => l10n.intervention_noChange,
      null => l10n.intervention_unknown,
    };
    final intensityLabel = switch (last.intensity) {
      1 => l10n.intensity_low,
      2 => l10n.intensity_medium,
      3 => l10n.intensity_high,
      _ => '${last.intensity}',
    };
    final recoveryText = last.recoveryTimeSec != null
        ? '${(last.recoveryTimeSec! / 60).toStringAsFixed(1)} ${l10n.time_minutes}'
        : '—';
    final effectivenessText =
        last.effectivenessPct != null ? '${last.effectivenessPct!.toStringAsFixed(0)}%' : '—';
    final detectionText = last.detectionMarkers.isNotEmpty
        ? last.detectionMarkers.join(' + ')
        : l10n.intervention_detected_fallback;
    final durationText = '${(last.durationSec / 60).ceil()} ${l10n.time_minutes}';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            color: AppColors.surfaceVariant.withValues(alpha: 0.6),
            child: Row(
              children: [
                Text(l10n.intervention_lastCycle, style: AppTextStyles.titleSmall),
                const Spacer(),
                Text(
                  timeAgo,
                  style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.cardBorder),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _StepRow(
                  label: l10n.intervention_detected,
                  icon: Icons.warning_amber_rounded,
                  iconColor: AppColors.mildElevated,
                  content: detectionText,
                  boxed: false,
                ),
                const _StepArrow(),
                _StepRow(
                  label: l10n.intervention_label,
                  icon: Icons.bolt,
                  iconColor: AppColors.supportActive,
                  content: last.interventionType,
                  subContent: '$durationText  •  $intensityLabel ${l10n.intervention_intensity_suffix}',
                  boxColor: AppColors.supportActive.withValues(alpha: 0.08),
                  boxBorderColor: AppColors.supportActive.withValues(alpha: 0.2),
                  boxed: true,
                ),
                const _StepArrow(),
                _StepRow(
                  label: l10n.intervention_outcome,
                  icon: Icons.check_circle_outline,
                  iconColor: outcomeColor,
                  content: outcomeLabel,
                  subContent: '${l10n.intervention_recovery}: $recoveryText  •  ${l10n.intervention_effectiveness}: $effectivenessText',
                  boxColor: outcomeColor.withValues(alpha: 0.08),
                  boxBorderColor: outcomeColor.withValues(alpha: 0.2),
                  boxed: true,
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.cardBorder),
          InkWell(
            onTap: () => context.go('/history'),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    l10n.intervention_viewAll,
                    style: AppTextStyles.titleSmall.copyWith(
                      color: const Color(0xFF4A7C9E),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.arrow_forward, size: 16, color: Color(0xFF4A7C9E)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimeAgo(DateTime dt, AppLocalizations l10n) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return l10n.time_minutesAgo(diff.inMinutes);
    if (diff.inHours < 24) return l10n.time_hoursAgo(diff.inHours);
    return l10n.time_daysAgo(diff.inDays);
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.content,
    this.subContent,
    this.boxColor,
    this.boxBorderColor,
    required this.boxed,
  });
  final String label;
  final IconData icon;
  final Color iconColor;
  final String content;
  final String? subContent;
  final Color? boxColor;
  final Color? boxBorderColor;
  final bool boxed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.labelSmall.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 8),
        if (boxed)
          Container(
            decoration: BoxDecoration(
              color: boxColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: boxBorderColor ?? Colors.transparent),
            ),
            padding: const EdgeInsets.all(14),
            child: _rowContent(),
          )
        else
          _rowContent(),
      ],
    );
  }

  Widget _rowContent() => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  content,
                  style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w500),
                ),
                if (subContent != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subContent!,
                    style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ],
            ),
          ),
        ],
      );
}

class _StepArrow extends StatelessWidget {
  const _StepArrow();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Center(
        child: Container(
          width: 32,
          height: 32,
          decoration: const BoxDecoration(
            color: AppColors.surfaceVariant,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.arrow_downward, size: 16, color: AppColors.textSecondary),
        ),
      ),
    );
  }
}

// ── DeviceStatusCard ──────────────────────────────────────────────────────────
class DeviceStatusCard extends StatelessWidget {
  const DeviceStatusCard({super.key, this.bleState, this.reading});
  final BleConnectionState? bleState;
  final SensorReading? reading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isConnected = bleState == BleConnectionState.active;
    final connColor = isConnected ? AppColors.regulated : AppColors.noDevice;
    final connLabel = isConnected ? l10n.dashboard_connected : _bleStateLabel(bleState, l10n);
    final batteryLevel = reading?.battery ?? 0;
    final batteryColor = batteryLevel > 50
        ? AppColors.regulated
        : batteryLevel > 20
            ? AppColors.mildElevated
            : AppColors.highActivation;

    return Semantics(
      label: '${l10n.dashboard_deviceStatus}: $connLabel',
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.cardBorder),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.dashboard_deviceStatus, style: AppTextStyles.titleSmall),
            const SizedBox(height: 16),
            _StatusRow(
              icon: isConnected ? Icons.wifi : Icons.wifi_off,
              iconColor: connColor,
              label: l10n.device_connection,
              value: connLabel,
              valueColor: connColor,
            ),
            if (reading != null) ...[
              const SizedBox(height: 12),
              _StatusRow(
                icon: batteryLevel > 20 ? Icons.battery_std : Icons.battery_alert,
                iconColor: batteryColor,
                label: l10n.device_battery,
                value: '$batteryLevel%',
                valueColor: batteryColor,
              ),
            ],
            const SizedBox(height: 16),
            const Divider(color: AppColors.cardBorder, height: 1),
            const SizedBox(height: 16),
            Text(
              l10n.device_sensorHealth,
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _SensorChip(label: l10n.sensor_emg, isOptimal: isConnected),
                const SizedBox(width: 8),
                _SensorChip(label: l10n.sensor_heart, isOptimal: isConnected),
                const SizedBox(width: 8),
                _SensorChip(label: l10n.sensor_motion, isOptimal: isConnected),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(color: AppColors.cardBorder, height: 1),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.device_lastSync,
                  style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary),
                ),
                Text(
                  isConnected ? l10n.time_minutesAgo(2) : '—',
                  style: AppTextStyles.labelSmall.copyWith(fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _bleStateLabel(BleConnectionState? s, AppLocalizations l10n) => switch (s) {
        BleConnectionState.scanning => l10n.ble_scanning,
        BleConnectionState.connecting => l10n.ble_connecting,
        BleConnectionState.disconnected => l10n.ble_disconnected,
        BleConnectionState.scanFailed => l10n.ble_scanFailed,
        BleConnectionState.connectFailed => l10n.ble_connectFailed,
        _ => l10n.ble_unknown,
      };
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.valueColor,
  });
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: 8),
        Text(label, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
        const Spacer(),
        Text(
          value,
          style: AppTextStyles.bodyMedium.copyWith(color: valueColor, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}

class _SensorChip extends StatelessWidget {
  const _SensorChip({required this.label, required this.isOptimal});
  final String label;
  final bool isOptimal;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Icon(
              isOptimal ? Icons.check_circle_outline : Icons.radio_button_unchecked,
              size: 18,
              color: isOptimal ? AppColors.regulated : AppColors.textSecondary,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── QuickActionsSection ───────────────────────────────────────────────────────
class QuickActionsSection extends StatelessWidget {
  const QuickActionsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.dashboard_quickActions, style: AppTextStyles.titleSmall),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _ActionCard(
                icon: Icons.sensors,
                label: l10n.dashboard_liveStatus,
                description: l10n.quick_liveStatusDesc,
                gradient: const [Color(0xFF4A7C9E), AppColors.regulated],
                onTap: () => context.push('/live'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ActionCard(
                icon: Icons.favorite_outline,
                label: l10n.quick_requestSupport,
                description: l10n.quick_requestSupportDesc,
                gradient: [AppColors.regulated, const Color(0xFF7FA3BC)],
                onTap: () => context.push('/support'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _ActionCard(
          icon: Icons.trending_up,
          label: l10n.quick_viewProgress,
          description: l10n.quick_viewProgressDesc,
          gradient: const [Color(0xFF7FA3BC), AppColors.supportActive],
          onTap: () => context.push('/progress'),
          fullWidth: true,
        ),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.label,
    required this.description,
    required this.gradient,
    required this.onTap,
    this.fullWidth = false,
  });
  final IconData icon;
  final String label;
  final String description;
  final List<Color> gradient;
  final VoidCallback onTap;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: gradient,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: gradient.first.withValues(alpha: 0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: fullWidth ? _wideContent() : _tallContent(),
        ),
      ),
    );
  }

  Widget _iconBox() => Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: Colors.white, size: 24),
      );

  Widget _tallContent() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _iconBox(),
          const SizedBox(height: 16),
          Text(
            label,
            style: AppTextStyles.titleSmall.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: AppTextStyles.labelSmall.copyWith(color: Colors.white.withValues(alpha: 0.8)),
          ),
        ],
      );

  Widget _wideContent() => Row(
        children: [
          _iconBox(),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyles.titleSmall
                      .copyWith(color: Colors.white, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: AppTextStyles.labelSmall
                      .copyWith(color: Colors.white.withValues(alpha: 0.8)),
                ),
              ],
            ),
          ),
        ],
      );
}

// ── Disclaimer Footer ─────────────────────────────────────────────────────────
class _DisclaimerFooter extends StatelessWidget {
  const _DisclaimerFooter();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        l10n.dashboard_disclaimer,
        style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary),
        textAlign: TextAlign.center,
      ),
    );
  }
}

// ── Loading / Error placeholders ──────────────────────────────────────────────
class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
      ),
      padding: const EdgeInsets.all(24),
      child: const Center(child: CircularProgressIndicator()),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.error),
          const SizedBox(width: 8),
          Text(l10n.history_loadError, style: AppTextStyles.bodyMedium),
        ],
      ),
    );
  }
}
