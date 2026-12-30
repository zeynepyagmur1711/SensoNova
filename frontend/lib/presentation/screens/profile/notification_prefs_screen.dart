import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../providers/auth_provider.dart';

class NotificationPrefsScreen extends ConsumerStatefulWidget {
  const NotificationPrefsScreen({super.key});

  @override
  ConsumerState<NotificationPrefsScreen> createState() =>
      _NotificationPrefsScreenState();
}

class _NotificationPrefsScreenState
    extends ConsumerState<NotificationPrefsScreen> {
  bool _email = true;
  bool _push = true;
  bool _alerts = true;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncPrefs(ref.watch(authProvider).valueOrNull);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authState = ref.watch(authProvider);
    _syncPrefs(authState.valueOrNull);
    final isLoading = authState.isLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.profile_notificationsTitle),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: SwitchListTile(
                title: Text(l10n.profile_emailNotifications),
                value: _email,
                onChanged: (value) => setState(() => _email = value),
                activeThumbColor: AppColors.regulated,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: SwitchListTile(
                title: Text(l10n.profile_pushNotifications),
                value: _push,
                onChanged: (value) => setState(() => _push = value),
                activeThumbColor: AppColors.regulated,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: SwitchListTile(
                title: Text(l10n.profile_alertNotifications),
                value: _alerts,
                onChanged: (value) => setState(() => _alerts = value),
                activeThumbColor: AppColors.regulated,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: isLoading ? null : _submit,
                child: isLoading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : Text(l10n.common_save),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _syncPrefs(AuthState? user) {
    final prefs = user is Authenticated ? user.user.notificationPrefs : null;
    if (prefs != null && !_initialized) {
      _email = prefs.email;
      _push = prefs.push;
      _alerts = prefs.alerts;
      _initialized = true;
    }
  }

  Future<void> _submit() async {
    final user = ref.read(authProvider).valueOrNull;
    if (user is! Authenticated) return;

    await ref.read(authProvider.notifier).saveProfile(
          fullName: user.user.fullName,
          phone: user.user.phone,
          notificationPrefs: user.user.notificationPrefs.copyWith(
            email: _email,
            push: _push,
            alerts: _alerts,
          ),
        );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.profile_prefsSaved),
        ),
      );
      Navigator.of(context).pop();
    }
  }
}
