import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/entities/user_profile.dart';
import '../../../domain/entities/user_role.dart';
import '../../providers/app_prefs_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/figma/figma_avatar.dart';
import '../../widgets/figma/figma_card.dart';
import '../../widgets/figma/figma_list_tile.dart';
import '../../widgets/figma/figma_screen_header.dart';
import '../../widgets/figma/figma_section_label.dart';
import '../../widgets/figma/figma_selectable_card.dart';
import '../../widgets/figma/figma_switch.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _languageExpanded = false;
  bool _pushNotifications = true;
  bool _interventionAlerts = true;
  bool _deviceAlerts = true;
  bool _therapistMessages = true;
  bool _dataSharing = true;
  bool _biometricAuth = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final prefs = ref.watch(appPrefsProvider).valueOrNull;
    final user = ref.watch(currentUserProvider).valueOrNull;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          FigmaScreenHeader(
            title: l10n.settings_title,
            subtitle: l10n.settings_subtitle,
            showBackButton: true,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                _ProfileSection(
                  user: user,
                  onPersonalInfoTap: () => _showComingSoon(context),
                  onEmailTap: () => _showComingSoon(context),
                  onPhoneTap: () => _showComingSoon(context),
                ),
                const SizedBox(height: 24),
                FigmaSectionLabel(l10n.settings_notifications),
                FigmaCard(
                  child: Column(
                    children: [
                      _ToggleTile(
                        icon: Icons.notifications_outlined,
                        title: l10n.settings_pushNotifications,
                        subtitle: l10n.settings_pushNotificationsDesc,
                        value: _pushNotifications,
                        onChanged: (v) => setState(() => _pushNotifications = v),
                      ),
                      _ToggleTile(
                        title: l10n.settings_interventionAlerts,
                        subtitle: l10n.settings_interventionAlertsDesc,
                        value: _interventionAlerts,
                        onChanged: (v) => setState(() => _interventionAlerts = v),
                      ),
                      _ToggleTile(
                        title: l10n.settings_deviceAlerts,
                        subtitle: l10n.settings_deviceAlertsDesc,
                        value: _deviceAlerts,
                        onChanged: (v) => setState(() => _deviceAlerts = v),
                      ),
                      _ToggleTile(
                        title: l10n.settings_therapistMessages,
                        subtitle: l10n.settings_therapistMessagesDesc,
                        value: _therapistMessages,
                        showDivider: false,
                        onChanged: (v) => setState(() => _therapistMessages = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                FigmaSectionLabel(l10n.settings_preferences),
                FigmaCard(
                  child: Column(
                    children: [
                      _LanguageTile(
                        currentLanguage: prefs?.language,
                        expanded: _languageExpanded,
                        onTap: () => setState(
                            () => _languageExpanded = !_languageExpanded),
                      ),
                      if (_languageExpanded) ...[
                        const Divider(height: 1, color: AppColors.cardBorder),
                        _LanguageSelector(
                          currentLanguage: prefs?.language,
                          onSelect: _selectLanguage,
                        ),
                      ],
                      const Divider(height: 1, color: AppColors.cardBorder),
                      FigmaListTile(
                        icon: Icons.palette_outlined,
                        title: l10n.settings_appearance,
                        subtitle: _modeLabel(context, prefs?.themeMode),
                        trailing: _chevron,
                        showDivider: false,
                        onTap: () => _showThemePicker(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                FigmaSectionLabel(l10n.settings_privacySecurity),
                FigmaCard(
                  child: Column(
                    children: [
                      FigmaListTile(
                        icon: Icons.shield_outlined,
                        title: l10n.settings_privacySettings,
                        subtitle: l10n.settings_privacySettingsDesc,
                        trailing: _chevron,
                        onTap: () => _showComingSoon(context),
                      ),
                      _ToggleTile(
                        icon: Icons.visibility_outlined,
                        title: l10n.settings_dataSharing,
                        subtitle: l10n.settings_dataSharingDesc,
                        value: _dataSharing,
                        onChanged: (v) => setState(() => _dataSharing = v),
                      ),
                      FigmaListTile(
                        icon: Icons.lock_outline,
                        title: l10n.settings_changePassword,
                        subtitle: l10n.settings_changePasswordDesc,
                        trailing: _chevron,
                        onTap: () => _showComingSoon(context),
                      ),
                      _ToggleTile(
                        icon: Icons.fingerprint,
                        title: l10n.settings_biometricAuth,
                        subtitle: l10n.settings_biometricAuthDesc,
                        value: _biometricAuth,
                        onChanged: (v) => setState(() => _biometricAuth = v),
                      ),
                      FigmaListTile(
                        icon: Icons.smartphone_outlined,
                        title: l10n.settings_connectedDevices,
                        subtitle: l10n.settings_connectedDevicesDesc,
                        trailing: _chevron,
                        showDivider: false,
                        onTap: () => context.push('/settings/device'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                FigmaSectionLabel(l10n.settings_dataManagement),
                FigmaCard(
                  child: Column(
                    children: [
                      FigmaListTile(
                        icon: Icons.download,
                        title: l10n.settings_exportData,
                        subtitle: l10n.settings_exportDataDesc,
                        trailing: _chevron,
                        onTap: () => _showExportDialog(context),
                      ),
                      FigmaListTile(
                        icon: Icons.delete_forever,
                        title: l10n.settings_deleteData,
                        subtitle: l10n.settings_deleteDataDesc,
                        iconColor: AppColors.error,
                        titleColor: AppColors.error,
                        trailing: _chevron,
                        showDivider: false,
                        onTap: () => _showDeleteConfirmation(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                FigmaSectionLabel(l10n.settings_account),
                FigmaCard(
                  child: Column(
                    children: [
                      FigmaListTile(
                        icon: Icons.person_outline,
                        title: l10n.settings_accountType,
                        subtitle: _roleLabel(context, user?.role),
                        trailing: _chevron,
                        onTap: () {},
                      ),
                      _LogoutButton(onTap: () => _confirmLogout(context)),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                _AppInfo(l10n: l10n),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static const _chevron = Icon(
    Icons.chevron_right,
    color: AppColors.textSecondary,
  );

  void _selectLanguage(AppLanguage lang) {
    ref.read(appPrefsProvider.notifier).setLanguage(lang);
    setState(() => _languageExpanded = false);
  }

  String _modeLabel(BuildContext context, ThemeMode? mode) {
    final l10n = AppLocalizations.of(context)!;
    switch (mode) {
      case ThemeMode.light:
        return l10n.settings_lightMode;
      case ThemeMode.dark:
        return l10n.settings_themeDark;
      case ThemeMode.system:
      case null:
        return l10n.settings_themeSystem;
    }
  }

  String _roleLabel(BuildContext context, UserRole? role) {
    final l10n = AppLocalizations.of(context)!;
    switch (role) {
      case UserRole.patient:
        return l10n.auth_role_patient;
      case UserRole.caregiver:
        return l10n.auth_role_caregiver;
      case UserRole.therapist:
        return l10n.auth_role_therapist;
      case null:
        return l10n.settings_patient;
    }
  }

  void _showThemePicker(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ThemeOption(
              label: l10n.settings_themeLight,
              selected: ref.read(appPrefsProvider).valueOrNull?.themeMode ==
                  ThemeMode.light,
              onTap: () => _setTheme(ThemeMode.light),
            ),
            _ThemeOption(
              label: l10n.settings_themeDark,
              selected: ref.read(appPrefsProvider).valueOrNull?.themeMode ==
                  ThemeMode.dark,
              onTap: () => _setTheme(ThemeMode.dark),
            ),
            _ThemeOption(
              label: l10n.settings_themeSystem,
              selected: ref.read(appPrefsProvider).valueOrNull?.themeMode ==
                      ThemeMode.system ||
                  ref.read(appPrefsProvider).valueOrNull?.themeMode == null,
              onTap: () => _setTheme(ThemeMode.system),
            ),
          ],
        ),
      ),
    );
  }

  void _setTheme(ThemeMode mode) {
    ref.read(appPrefsProvider.notifier).setThemeMode(mode);
    Navigator.of(context).pop();
  }

  void _showComingSoon(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.settings_comingSoon)),
    );
  }

  void _showExportDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.settings_exportData),
        content: Text(l10n.settings_exportDataDesc),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.settings_exportStarted)),
              );
            },
            child: Text(l10n.common_continue),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.settings_deleteData),
        content: Text(l10n.settings_deleteDataDesc),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              _showDeleteFinalConfirmation(context);
            },
            child: Text(l10n.common_continue),
          ),
        ],
      ),
    );
  }

  void _showDeleteFinalConfirmation(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.settings_confirmDeleteTitle),
        content: Text(l10n.settings_confirmDeleteDesc),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.settings_dataDeleted)),
                );
              }
            },
            child: Text(l10n.settings_deleteData),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.settings_logOut),
        content: Text(l10n.settings_logoutConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              ref.read(authProvider.notifier).logout();
            },
            child: Text(l10n.settings_logOut),
          ),
        ],
      ),
    );
  }
}

class _ProfileSection extends StatelessWidget {
  const _ProfileSection({
    this.user,
    this.onPersonalInfoTap,
    this.onEmailTap,
    this.onPhoneTap,
  });

  final UserProfile? user;
  final VoidCallback? onPersonalInfoTap;
  final VoidCallback? onEmailTap;
  final VoidCallback? onPhoneTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FigmaSectionLabel(l10n.settings_profile),
        FigmaCard(
          child: Column(
            children: [
              FigmaListTile(
                leading: const FigmaAvatar(
                  size: 40,
                  icon: Icons.person,
                  showCamera: false,
                ),
                title: l10n.settings_personalInfo,
                subtitle: l10n.settings_personalInfoDesc,
                trailing: _chevron,
                onTap: onPersonalInfoTap,
              ),
              FigmaListTile(
                icon: Icons.mail_outline,
                title: l10n.settings_email,
                subtitle: user?.email ?? '',
                trailing: _chevron,
                onTap: onEmailTap,
              ),
              FigmaListTile(
                icon: Icons.phone_outlined,
                title: l10n.settings_phone,
                subtitle: user?.phone ?? l10n.settings_phoneNotSet,
                trailing: _chevron,
                showDivider: false,
                onTap: onPhoneTap,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

const _chevron = Icon(
  Icons.chevron_right,
  color: AppColors.textSecondary,
);

class _ToggleTile extends StatelessWidget {
  const _ToggleTile({
    this.icon,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
    this.showDivider = true,
  });

  final IconData? icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return FigmaListTile(
      icon: icon,
      title: title,
      subtitle: subtitle,
      trailing: FigmaSwitch(value: value, onChanged: onChanged),
      showDivider: showDivider,
      onTap: () => onChanged(!value),
    );
  }
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({
    required this.currentLanguage,
    required this.expanded,
    required this.onTap,
  });

  final AppLanguage? currentLanguage;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FigmaListTile(
      icon: Icons.language,
      title: l10n.settings_language,
      subtitle: _languageLabel(context, currentLanguage),
      trailing: _chevron,
      showDivider: !expanded,
      onTap: onTap,
    );
  }
}

class _LanguageSelector extends StatelessWidget {
  const _LanguageSelector({
    required this.currentLanguage,
    required this.onSelect,
  });

  final AppLanguage? currentLanguage;
  final ValueChanged<AppLanguage> onSelect;

  @override
  Widget build(BuildContext context) {
    final isTurkish = currentLanguage == AppLanguage.tr;
    return Container(
      color: AppColors.surfaceVariant.withValues(alpha: 0.5),
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FigmaSelectableCard(
            label: _languageLabel(context, AppLanguage.en),
            selected: !isTurkish,
            onTap: () => onSelect(AppLanguage.en),
            padding: const EdgeInsets.all(12),
            trailing: !isTurkish ? const Icon(Icons.check) : null,
          ),
          const SizedBox(height: 8),
          FigmaSelectableCard(
            label: _languageLabel(context, AppLanguage.tr),
            selected: isTurkish,
            onTap: () => onSelect(AppLanguage.tr),
            padding: const EdgeInsets.all(12),
            trailing: isTurkish ? const Icon(Icons.check) : null,
          ),
        ],
      ),
    );
  }
}

String _languageLabel(BuildContext context, AppLanguage? language) {
  final l10n = AppLocalizations.of(context)!;
  return language == AppLanguage.tr
      ? l10n.settings_languageTurkish
      : l10n.settings_languageEnglish;
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(label),
      trailing: selected
          ? const Icon(Icons.check, color: AppColors.regulated)
          : null,
      onTap: onTap,
    );
  }
}

class _LogoutButton extends StatelessWidget {
  const _LogoutButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.logout,
                color: AppColors.error,
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                l10n.settings_logOut,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.error,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppInfo extends StatelessWidget {
  const _AppInfo({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          l10n.settings_appInfo,
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.settings_version,
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _TextLink(label: l10n.settings_privacyPolicy),
            const _Separator(),
            _TextLink(label: l10n.settings_termsOfService),
            const _Separator(),
            _TextLink(label: l10n.settings_help),
          ],
        ),
      ],
    );
  }
}

class _TextLink extends StatelessWidget {
  const _TextLink({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: AppTextStyles.bodySmall.copyWith(
        color: AppColors.gradientStart,
      ),
    );
  }
}

class _Separator extends StatelessWidget {
  const _Separator();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Text(
        '•',
        style: AppTextStyles.bodySmall.copyWith(
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
