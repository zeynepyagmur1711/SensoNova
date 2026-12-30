import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/entities/sensor_reading.dart';
import '../../../domain/repositories/i_ble_repository.dart';
import '../../providers/app_prefs_provider.dart';
import '../../providers/ble_provider.dart';
import '../../providers/sensor_provider.dart';
import '../../widgets/figma/figma_card.dart';
import '../../widgets/figma/figma_gradient_button.dart';
import '../../widgets/figma/figma_icon_container.dart';
import '../../widgets/figma/figma_outlined_button.dart';
import '../../widgets/figma/figma_screen_header.dart';

const _baselineDurationSeconds = 30;

class BaselineCollectionScreen extends ConsumerStatefulWidget {
  const BaselineCollectionScreen({super.key});

  @override
  ConsumerState<BaselineCollectionScreen> createState() =>
      _BaselineCollectionScreenState();
}

class _BaselineCollectionScreenState
    extends ConsumerState<BaselineCollectionScreen> {
  bool _isCollecting = false;
  bool _isDone = false;
  int _elapsedSeconds = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startCollection() {
    final service = ref.read(bleServiceProvider);
    service.startBaseline();
    setState(() {
      _isCollecting = true;
      _isDone = false;
      _elapsedSeconds = 0;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _elapsedSeconds++);
      if (_elapsedSeconds >= _baselineDurationSeconds) {
        _finishCollection();
      }
    });
  }

  void _stopCollection() {
    final service = ref.read(bleServiceProvider);
    service.stopBaseline();
    _timer?.cancel();
    setState(() => _isCollecting = false);
  }

  void _finishCollection() {
    _timer?.cancel();
    final service = ref.read(bleServiceProvider);
    service.stopBaseline();
    setState(() {
      _isCollecting = false;
      _isDone = true;
    });
  }

  Future<void> _complete() async {
    await ref.read(appPrefsProvider.notifier).completeBaselineCollection();
    if (mounted) {
      context.go('/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bleState = ref.watch(bleConnectionStateProvider).valueOrNull;
    final isConnected = bleState == BleConnectionState.active;
    final reading = ref.watch(latestSensorReadingProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          FigmaScreenHeader(
            title: l10n.baseline_title,
            subtitle: l10n.baseline_subtitle,
            showBackButton: false,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _StatusCard(
                  isConnected: isConnected,
                  isCollecting: _isCollecting,
                  isDone: _isDone,
                  l10n: l10n,
                ),
                const SizedBox(height: 20),
                _ProgressCard(
                  elapsedSeconds: _elapsedSeconds,
                  isCollecting: _isCollecting,
                  isDone: _isDone,
                  l10n: l10n,
                ),
                const SizedBox(height: 20),
                _SensorPreviewCard(
                  reading: reading,
                  l10n: l10n,
                ),
                const SizedBox(height: 24),
                if (_isDone)
                  FigmaGradientButton(
                    label: l10n.baseline_complete,
                    icon: Icons.check,
                    onPressed: _complete,
                  )
                else if (_isCollecting)
                  FigmaOutlinedButton(
                    label: l10n.baseline_stop,
                    icon: Icons.stop,
                    foregroundColor: AppColors.error,
                    borderColor: AppColors.error,
                    onPressed: _stopCollection,
                  )
                else
                  FigmaGradientButton(
                    label: l10n.baseline_start,
                    icon: Icons.play_arrow,
                    onPressed: isConnected ? _startCollection : null,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.isConnected,
    required this.isCollecting,
    required this.isDone,
    required this.l10n,
  });

  final bool isConnected;
  final bool isCollecting;
  final bool isDone;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final color = isDone
        ? AppColors.success
        : isCollecting
            ? AppColors.mildElevated
            : isConnected
                ? AppColors.regulated
                : AppColors.error;
    final icon = isDone
        ? Icons.check_circle_outline
        : isCollecting
            ? Icons.sensors
            : isConnected
                ? Icons.bluetooth_connected
                : Icons.bluetooth_disabled;
    final status = isDone
        ? l10n.baseline_done_message
        : isCollecting
            ? l10n.baseline_collecting
            : isConnected
                ? l10n.baseline_ready
                : l10n.live_noDevice;

    return FigmaCard(
      backgroundColor: color.withValues(alpha: 0.08),
      borderColor: color.withValues(alpha: 0.25),
      child: Row(
        children: [
          FigmaIconContainer(icon: icon, color: color, size: 48, iconSize: 26),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              status,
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

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.elapsedSeconds,
    required this.isCollecting,
    required this.isDone,
    required this.l10n,
  });

  final int elapsedSeconds;
  final bool isCollecting;
  final bool isDone;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final progress = (elapsedSeconds / _baselineDurationSeconds).clamp(0.0, 1.0);
    return FigmaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.baseline_progress(elapsedSeconds),
            style: AppTextStyles.titleLarge.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: isDone ? 1 : progress,
              minHeight: 12,
              backgroundColor: AppColors.cardBorder,
              valueColor: AlwaysStoppedAnimation<Color>(
                isDone ? AppColors.success : AppColors.gradientStart,
              ),
            ),
          ),
          if (!isCollecting && !isDone) ...[
            const SizedBox(height: 12),
            Text(
              l10n.baseline_subtitle,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SensorPreviewCard extends StatelessWidget {
  const _SensorPreviewCard({
    required this.reading,
    required this.l10n,
  });

  final SensorReading? reading;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final metrics = [
      (l10n.sensors_emg, '${reading?.emgRms.toStringAsFixed(0) ?? '--'} µV'),
      (l10n.sensors_heartRate, '${reading?.hr ?? '--'} bpm'),
      (l10n.sensors_motion, '${((reading?.imuActivity ?? 0) * 100).round()}%'),
      (l10n.sensors_eda, '${reading?.gsrScl.toStringAsFixed(1) ?? '--'} µS'),
    ];

    return FigmaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.sensors_title,
            style: AppTextStyles.titleLarge.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: metrics.map((m) {
              return Expanded(
                child: _MetricBox(label: m.$1, value: m.$2),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _MetricBox extends StatelessWidget {
  const _MetricBox({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: AppTextStyles.titleSmall.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.gradientStart,
            ),
          ),
          const SizedBox(height: 4),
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
