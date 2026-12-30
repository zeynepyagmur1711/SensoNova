import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/ble_provider.dart';
import '../providers/sensor_provider.dart';
import '../providers/haptic_provider.dart';
import '../../core/l10n/app_localizations.dart';
import '../../domain/repositories/i_ble_repository.dart';
import '../../domain/entities/regulation_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

// B5 StatusBanner — priority: intervening > warning > disconnected > connected (hidden)
// Section 13 accessibility: liveRegion=true, color + icon + text triple
class StatusBanner extends ConsumerWidget {
  const StatusBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final bleState = ref.watch(bleConnectionStateProvider).valueOrNull;
    final regulationState = ref.watch(regulationStateProvider);
    final isHapticActive = ref.watch(isHapticActiveProvider);

    final bannerData = _resolveBanner(bleState, regulationState, isHapticActive, l10n);
    if (bannerData == null) return const SizedBox.shrink();

    return Semantics(
      liveRegion: true,
      label: bannerData.label,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: double.infinity,
        color: bannerData.color,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Icon(bannerData.icon, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                bannerData.label,
                style: AppTextStyles.labelLarge.copyWith(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  _BannerData? _resolveBanner(
    BleConnectionState? bleState,
    RegulationState regulationState,
    bool isHapticActive,
    AppLocalizations l10n,
  ) {
    if (isHapticActive) {
      return _BannerData(
        color: AppColors.supportActive,
        icon: Icons.bolt,
        label: l10n.status_intervening_banner,
      );
    }

    if (regulationState == RegulationState.highRisk) {
      return _BannerData(
        color: AppColors.highActivation,
        icon: Icons.error_outline,
        label: l10n.status_high_banner,
      );
    }

    if (regulationState == RegulationState.mildDysregulation) {
      return _BannerData(
        color: AppColors.mildElevated,
        icon: Icons.warning_amber_outlined,
        label: l10n.status_mild_banner,
      );
    }

    if (bleState == BleConnectionState.disconnected ||
        bleState == BleConnectionState.scanFailed ||
        bleState == BleConnectionState.connectFailed) {
      return _BannerData(
        color: AppColors.noDevice,
        icon: Icons.bluetooth_disabled,
        label: l10n.status_noDevice_banner,
      );
    }

    if (bleState == BleConnectionState.scanning ||
        bleState == BleConnectionState.connecting) {
      return _BannerData(
        color: AppColors.bleConnecting,
        icon: Icons.bluetooth_searching,
        label: l10n.status_connecting_banner,
      );
    }

    return null;
  }
}

class _BannerData {
  const _BannerData({required this.color, required this.icon, required this.label});
  final Color color;
  final IconData icon;
  final String label;
}
