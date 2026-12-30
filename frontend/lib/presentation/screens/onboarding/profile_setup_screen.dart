import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/entities/notification_prefs.dart';
import '../../providers/app_prefs_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/figma/figma_action_card.dart';
import '../../widgets/figma/figma_avatar.dart';
import '../../widgets/figma/figma_card.dart';
import '../../widgets/figma/figma_gradient_button.dart';
import '../../widgets/figma/figma_input_field.dart';
import '../../widgets/figma/figma_selectable_card.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  String? _selectedAgeGroup;
  String? _selectedGoal;
  final List<String> _selectedPreferences = [];
  bool _caregiverConnected = false;
  bool _therapistLinked = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authState = ref.watch(authProvider);
    final isLoading = authState.valueOrNull is AuthLoading;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.background, Color(0xFFE8F1F8)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(l10n),
                  Expanded(
                    child: Form(
                      key: _formKey,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildPhotoCard(l10n),
                            const SizedBox(height: 16),
                            _buildBasicInfoCard(l10n),
                            const SizedBox(height: 16),
                            _buildGoalCard(l10n),
                            const SizedBox(height: 16),
                            _buildPreferencesCard(l10n),
                            const SizedBox(height: 16),
                            _buildConnectionCards(l10n),
                            const SizedBox(height: 100),
                          ],
                        ),
                      ),
                    ),
                  ),
                  _buildBottomButton(l10n, isLoading),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.profile_setup_title,
            style: AppTextStyles.headlineLarge,
          ),
          const SizedBox(height: 6),
          Text(
            l10n.profile_setup_subtitle,
            style: AppTextStyles.bodyLarge.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoCard(AppLocalizations l10n) {
    return FigmaCard(
      borderRadius: 16,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          FigmaAvatar(
            size: 80,
            onCameraTap: () => _showComingSoon(l10n),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.profile_photoTitle,
                style: AppTextStyles.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.profile_photoSubtitle,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBasicInfoCard(AppLocalizations l10n) {
    final ageGroups = [
      l10n.profile_ageGroup_child,
      l10n.profile_ageGroup_teen,
      l10n.profile_ageGroup_adult,
      l10n.profile_ageGroup_senior,
    ];

    return FigmaCard(
      borderRadius: 16,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.profile_basicInfo,
            style: AppTextStyles.bodyLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          FigmaInputField(
            controller: _nameController,
            label: l10n.profile_name,
            hint: l10n.profile_namePlaceholder,
            textInputAction: TextInputAction.done,
            borderRadius: 12,
            contentPadding: const EdgeInsets.symmetric(
              vertical: 12,
              horizontal: 16,
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return l10n.validation_required;
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          Text(
            l10n.profile_ageGroup,
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 3.2,
            children: ageGroups.map((group) {
              return FigmaSelectableCard(
                label: group,
                selected: _selectedAgeGroup == group,
                onTap: () => setState(() => _selectedAgeGroup = group),
                borderRadius: 12,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalCard(AppLocalizations l10n) {
    final goals = [
      l10n.profile_goal_anxiety,
      l10n.profile_goal_focus,
      l10n.profile_goal_sensory,
      l10n.profile_goal_sleep,
      l10n.profile_goal_emotional,
      l10n.profile_goal_routine,
    ];

    return FigmaCard(
      borderRadius: 16,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.profile_primaryGoal,
            style: AppTextStyles.bodyLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          ...goals.map((goal) {
            final selected = _selectedGoal == goal;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: FigmaSelectableCard(
                label: goal,
                selected: selected,
                onTap: () => setState(() => _selectedGoal = goal),
                borderRadius: 12,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                trailing: selected ? const Icon(Icons.check) : null,
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPreferencesCard(AppLocalizations l10n) {
    final preferences = [
      _Preference(id: 'deep-pressure', label: l10n.profile_pref_deepPressure),
      _Preference(id: 'vibration', label: l10n.profile_pref_vibration),
      _Preference(id: 'gentle-alerts', label: l10n.profile_pref_gentleAlerts),
      _Preference(id: 'visual-cues', label: l10n.profile_pref_visualCues),
    ];

    return FigmaCard(
      borderRadius: 16,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.profile_sensoryPreferences,
            style: AppTextStyles.bodyLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.profile_sensoryPreferencesSubtitle,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.8,
            children: preferences.map((pref) {
              final selected = _selectedPreferences.contains(pref.id);
              return FigmaSelectableCard(
                label: pref.label,
                selected: selected,
                onTap: () => _togglePreference(pref.id),
                borderRadius: 12,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                trailing: selected ? const Icon(Icons.check) : null,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectionCards(AppLocalizations l10n) {
    return Column(
      children: [
        FigmaActionCard(
          icon: Icons.people_outline,
          title: l10n.profile_connectCaregiver,
          subtitle: l10n.profile_connectCaregiverDesc,
          borderRadius: 16,
          onTap: () => setState(() {
            _caregiverConnected = !_caregiverConnected;
            _showComingSoon(l10n);
          }),
          iconColor: AppColors.regulated,
          iconBackgroundColor: AppColors.regulated,
        ),
        const SizedBox(height: 12),
        FigmaActionCard(
          icon: Icons.medical_services_outlined,
          title: l10n.profile_linkTherapist,
          subtitle: l10n.profile_linkTherapistDesc,
          borderRadius: 16,
          onTap: () => setState(() {
            _therapistLinked = !_therapistLinked;
            _showComingSoon(l10n);
          }),
          iconColor: AppColors.supportActive,
          iconBackgroundColor: AppColors.supportActive,
        ),
      ],
    );
  }

  Widget _buildBottomButton(AppLocalizations l10n, bool isLoading) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.background,
            AppColors.background.withValues(alpha: 0.95),
          ],
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
        ),
      ),
      child: FigmaGradientButton(
        label: l10n.common_continue,
        borderRadius: 12,
        isLoading: isLoading,
        onPressed: isLoading ? null : _submit,
      ),
    );
  }

  void _togglePreference(String id) {
    setState(() {
      if (_selectedPreferences.contains(id)) {
        _selectedPreferences.remove(id);
      } else {
        _selectedPreferences.add(id);
      }
    });
  }

  void _showComingSoon(AppLocalizations l10n) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.profile_comingSoon)),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final fullName = _nameController.text.trim();
    final prefs = NotificationPrefs(
      email: true,
      push: true,
      alerts: true,
    );

    final authNotifier = ref.read(authProvider.notifier);
    await authNotifier.saveProfile(
      fullName: fullName,
      notificationPrefs: prefs,
      ageGroup: _selectedAgeGroup,
      usageGoal: _selectedGoal,
      sensoryPreferences: _selectedPreferences,
    );

    await ref.read(appPrefsProvider.notifier).completeProfileSetup();
    if (mounted) {
      context.go('/dashboard');
    }
  }
}

class _Preference {
  const _Preference({required this.id, required this.label});

  final String id;
  final String label;
}
