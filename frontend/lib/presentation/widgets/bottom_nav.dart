import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/ble_provider.dart';
import '../../core/l10n/app_localizations.dart';
import '../../domain/repositories/i_ble_repository.dart';

class MainShell extends ConsumerWidget {
  const MainShell({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final bleState = ref.watch(bleConnectionStateProvider);
    final isDisconnected = bleState.valueOrNull == BleConnectionState.disconnected ||
        bleState.valueOrNull == BleConnectionState.scanFailed;

    final location = GoRouterState.of(context).uri.path;

    final tabs = [
      (path: '/dashboard', label: l10n.nav_dashboard, icon: Icons.dashboard_outlined, activeIcon: Icons.dashboard),
      (path: '/history', label: l10n.nav_history, icon: Icons.history_outlined, activeIcon: Icons.history),
      (path: '/profile', label: l10n.nav_profile, icon: Icons.person_outline, activeIcon: Icons.person),
    ];

    final currentIndex = tabs.indexWhere((t) => location.startsWith(t.path));

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex < 0 ? 0 : currentIndex,
        onDestinationSelected: (i) => context.go(tabs[i].path),
        destinations: tabs.map((tab) {
          final isDashboard = tab.path == '/dashboard';
          return NavigationDestination(
            icon: Semantics(
              label: tab.label,
              child: Badge(
                isLabelVisible: isDashboard && isDisconnected,
                label: const Text('!'),
                child: Icon(tab.icon),
              ),
            ),
            selectedIcon: Icon(tab.activeIcon),
            label: tab.label,
          );
        }).toList(),
      ),
    );
  }
}
