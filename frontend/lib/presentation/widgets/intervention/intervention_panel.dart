import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/entities/regulation_state.dart';
import '../../../domain/repositories/i_ble_repository.dart';
import '../../providers/ble_provider.dart';
import '../../providers/haptic_provider.dart';
import '../../providers/intervention_log_provider.dart';

/// Reusable intervention control panel.
///
/// Provides pressure and vibration controls and sends commands through the
/// active [BleService]. Commands are recorded in the local intervention log.
class InterventionPanel extends ConsumerStatefulWidget {
  const InterventionPanel({super.key});

  @override
  ConsumerState<InterventionPanel> createState() => _InterventionPanelState();
}

class _InterventionPanelState extends ConsumerState<InterventionPanel> {
  double _pressure = 0;
  bool _vibrationEnabled = false;
  VibrationMode _vibrationMode = VibrationMode.pulse;
  double _vibrationIntensity = 50;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hapticState = ref.watch(hapticCommandProvider);
    final isActive = hapticState.valueOrNull == HapticState.active;
    final isConnected = ref.watch(bleConnectionStateProvider).valueOrNull ==
        BleConnectionState.active;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.support_manualTitle, style: AppTextStyles.titleLarge),
            const SizedBox(height: 16),
            _buildPressureSection(l10n),
            const SizedBox(height: 20),
            _buildVibrationSection(l10n),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: isConnected ? _send : null,
                    child: Text(l10n.support_send),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: isActive && isConnected ? _stop : null,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 52),
                    ),
                    child: Text(l10n.support_stop),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPressureSection(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.support_pressure, style: AppTextStyles.titleMedium),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Slider(
                value: _pressure,
                min: 0,
                max: 100,
                divisions: 20,
                label: '${_pressure.round()}%',
                onChanged: (value) => setState(() => _pressure = value),
              ),
            ),
            SizedBox(
              width: 48,
              child: Text(
                '${_pressure.round()}%',
                style: AppTextStyles.bodyMedium,
                textAlign: TextAlign.end,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildVibrationSection(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(l10n.support_vibration, style: AppTextStyles.titleMedium),
            Switch(
              value: _vibrationEnabled,
              onChanged: (value) => setState(() => _vibrationEnabled = value),
              activeThumbColor: AppColors.regulated,
            ),
          ],
        ),
        if (_vibrationEnabled) ...[
          const SizedBox(height: 8),
          SegmentedButton<VibrationMode>(
            segments: [
              ButtonSegment(
                value: VibrationMode.continuous,
                label: Text(l10n.support_mode_continuous),
              ),
              ButtonSegment(
                value: VibrationMode.pulse,
                label: Text(l10n.support_mode_pulse),
              ),
            ],
            selected: {_vibrationMode},
            onSelectionChanged: (selected) {
              if (selected.isNotEmpty) {
                setState(() => _vibrationMode = selected.first);
              }
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(l10n.support_intensity, style: AppTextStyles.bodyMedium),
              Expanded(
                child: Slider(
                  value: _vibrationIntensity,
                  min: 0,
                  max: 100,
                  divisions: 10,
                  label: '${_vibrationIntensity.round()}%',
                  onChanged: (value) =>
                      setState(() => _vibrationIntensity = value),
                ),
              ),
              SizedBox(
                width: 40,
                child: Text(
                  '${_vibrationIntensity.round()}%',
                  style: AppTextStyles.bodyMedium,
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context)!;
    final deviceId = 'fake-device-001';
    final notifier = ref.read(hapticCommandProvider.notifier);

    if (_pressure > 0) {
      await notifier.sendPressure(_pressure.round(), deviceId);
    }
    if (_vibrationEnabled) {
      await notifier.sendVibration(
        mode: _vibrationMode,
        intensity: _vibrationIntensity.round(),
        deviceId: deviceId,
      );
    }

    final lastCommand = notifier.lastCommand;
    if (lastCommand != null) {
      await ref
          .read(interventionLogProvider.notifier)
          .logHapticCommand(lastCommand);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.support_commandSent)),
      );
    }
  }

  Future<void> _stop() async {
    final deviceId = 'fake-device-001';
    await ref.read(hapticCommandProvider.notifier).stop(deviceId);
    final lastCommand = ref.read(hapticCommandProvider.notifier).lastCommand;
    if (lastCommand != null) {
      await ref
          .read(interventionLogProvider.notifier)
          .logHapticCommand(lastCommand);
    }
  }
}
