import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../providers/ble_provider.dart';
import '../../../domain/repositories/i_ble_repository.dart';
import '../../widgets/figma/figma_badge.dart';
import '../../widgets/figma/figma_card.dart';
import '../../widgets/figma/figma_gradient_button.dart';
import '../../widgets/figma/figma_icon_container.dart';
import '../../widgets/figma/figma_outlined_button.dart';
import '../../widgets/figma/figma_screen_header.dart';

class DevicePairingScreen extends ConsumerWidget {
  const DevicePairingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final bleState = ref.watch(bleConnectionStateProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          FigmaScreenHeader(
            title: l10n.pairing_title,
            subtitle: l10n.pairing_subtitle,
            showBackButton: true,
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: CustomScrollView(
                  slivers: [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _StatusCard(state: bleState.valueOrNull),
                          const SizedBox(height: 24),
                          _FoundDevicesCard(state: bleState.valueOrNull),
                          const Spacer(),
                          FigmaGradientButton(
                            label: l10n.pairing_scan,
                            icon: Icons.bluetooth_searching,
                            onPressed: () => _startFakeScan(ref),
                          ),
                          const SizedBox(height: 12),
                          FigmaOutlinedButton(
                            label: l10n.pairing_disconnect,
                            icon: Icons.bluetooth_disabled,
                            foregroundColor: AppColors.error,
                            borderColor: AppColors.error,
                            onPressed: () => _disconnect(ref),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _startFakeScan(WidgetRef ref) {
    final service = ref.read(bleServiceProvider);
    service.connect('fake-device-001');
  }

  void _disconnect(WidgetRef ref) {
    final service = ref.read(bleServiceProvider);
    service.disconnect();
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({this.state});
  final BleConnectionState? state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final statusText = switch (state) {
      BleConnectionState.idle => l10n.ble_unknown,
      BleConnectionState.scanning => l10n.ble_scanning,
      BleConnectionState.connecting => l10n.ble_connecting,
      BleConnectionState.discoveringServices => l10n.ble_connecting,
      BleConnectionState.subscribing => l10n.ble_connecting,
      BleConnectionState.active => l10n.status_connected,
      BleConnectionState.disconnected => l10n.status_disconnected,
      BleConnectionState.scanFailed => l10n.ble_scanFailed,
      BleConnectionState.connectFailed => l10n.ble_connectFailed,
      null => l10n.ble_unknown,
    };

    return FigmaCard(
      backgroundColor: _color.withValues(alpha: 0.08),
      borderColor: _color.withValues(alpha: 0.25),
      child: Column(
        children: [
          _AnimatedBluetoothIcon(state: state, color: _color),
          const SizedBox(height: 20),
          Text(
            statusText,
            style: AppTextStyles.headlineSmall.copyWith(color: _color),
          ),
          const SizedBox(height: 8),
          Text(
            state == BleConnectionState.active
                ? l10n.pairing_success
                : l10n.pairing_found,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Color get _color {
    switch (state) {
      case BleConnectionState.active:
        return AppColors.regulated;
      case BleConnectionState.scanFailed:
      case BleConnectionState.connectFailed:
      case BleConnectionState.disconnected:
        return AppColors.error;
      case BleConnectionState.scanning:
      case BleConnectionState.connecting:
      case BleConnectionState.discoveringServices:
      case BleConnectionState.subscribing:
        return AppColors.mildElevated;
      case BleConnectionState.idle:
      case null:
        return AppColors.textDisabled;
    }
  }
}

class _AnimatedBluetoothIcon extends StatefulWidget {
  const _AnimatedBluetoothIcon({this.state, required this.color});
  final BleConnectionState? state;
  final Color color;

  @override
  State<_AnimatedBluetoothIcon> createState() => _AnimatedBluetoothIconState();
}

class _AnimatedBluetoothIconState extends State<_AnimatedBluetoothIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    if (_isActive) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant _AnimatedBluetoothIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_isActive) {
      if (!_controller.isAnimating) _controller.repeat(reverse: true);
    } else {
      _controller.stop();
      _controller.value = 1;
    }
  }

  bool get _isActive =>
      widget.state == BleConnectionState.scanning ||
      widget.state == BleConnectionState.connecting ||
      widget.state == BleConnectionState.discoveringServices ||
      widget.state == BleConnectionState.subscribing;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final scale = _isActive ? 1 + _controller.value * 0.15 : 1.0;
        return Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            color: widget.color.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Transform.scale(
              scale: scale,
              child: Icon(
                widget.state == BleConnectionState.active
                    ? Icons.bluetooth_connected
                    : Icons.bluetooth,
                size: 44,
                color: widget.color,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FoundDevicesCard extends StatelessWidget {
  const _FoundDevicesCard({this.state});
  final BleConnectionState? state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isConnected = state == BleConnectionState.active;

    return FigmaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.pairing_foundDevices,
                style: AppTextStyles.titleLarge.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              FigmaBadge(
                label: isConnected
                    ? l10n.pairing_connected
                    : l10n.pairing_scanning,
                color: isConnected
                    ? AppColors.regulated
                    : AppColors.textDisabled,
              ),
            ],
          ),
          const SizedBox(height: 16),
          _DeviceRow(
            icon: Icons.watch_outlined,
            title: l10n.pairing_deviceName,
            subtitle: isConnected
                ? l10n.pairing_pairedActive
                : l10n.pairing_tapScanToConnect,
            iconColor:
                isConnected ? AppColors.regulated : AppColors.textDisabled,
            signalStrength: isConnected ? _SignalStrength.strong : null,
            onTap: () {},
          ),
          if (isConnected) ...[
            const SizedBox(height: 16),
            const Divider(color: AppColors.cardBorder, height: 1),
            const SizedBox(height: 16),
            _DeviceInfoRow(
              icon: Icons.battery_full_outlined,
              label: l10n.pairing_battery,
              value: l10n.pairing_batteryLevel(85),
              color: AppColors.regulated,
              progress: 0.85,
            ),
            const SizedBox(height: 12),
            _DeviceInfoRow(
              icon: Icons.system_update_outlined,
              label: l10n.pairing_firmware,
              value: l10n.pairing_firmwareVersion('2.4.1'),
              color: AppColors.supportActive,
            ),
            const SizedBox(height: 12),
            _DeviceInfoRow(
              icon: Icons.wifi_tethering_outlined,
              label: l10n.pairing_signal,
              value: l10n.pairing_signalStrong,
              color: AppColors.gradientStart,
              trailing: const _SignalIcon(strength: _SignalStrength.strong),
            ),
          ],
        ],
      ),
    );
  }
}

enum _SignalStrength { strong, weak }

class _SignalIcon extends StatelessWidget {
  const _SignalIcon({required this.strength});

  final _SignalStrength strength;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (strength) {
      _SignalStrength.strong => (Icons.signal_cellular_alt, AppColors.regulated),
      _SignalStrength.weak =>
        (Icons.signal_cellular_alt_1_bar, AppColors.warning),
    };
    return Icon(icon, color: color, size: 20);
  }
}

class _DeviceRow extends StatelessWidget {
  const _DeviceRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.iconColor,
    this.signalStrength,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color iconColor;
  final _SignalStrength? signalStrength;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            FigmaIconContainer(
              icon: icon,
              color: iconColor,
              size: 48,
              iconSize: 24,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.bodyLarge.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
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
            if (signalStrength != null) ...[
              const SizedBox(width: 8),
              _SignalIcon(strength: signalStrength!),
            ],
          ],
        ),
      ),
    );
  }
}

class _DeviceInfoRow extends StatelessWidget {
  const _DeviceInfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.progress,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final double? progress;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        FigmaIconContainer(
          icon: icon,
          color: color,
          size: 36,
          iconSize: 18,
        ),
        const SizedBox(width: 12),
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
                style: AppTextStyles.bodyLarge.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        if (progress != null)
          SizedBox(
            width: 56,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: AppColors.cardBorder,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ),
        if (trailing != null) ...[
          const SizedBox(width: 8),
          trailing!,
        ],
      ],
    );
  }
}
