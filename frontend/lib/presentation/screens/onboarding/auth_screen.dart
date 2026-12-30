import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/entities/user_role.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/figma/figma_gradient_button.dart';
import '../../widgets/figma/figma_input_field.dart';
import '../../widgets/figma/figma_social_button.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isRegister = false;
  UserRole _selectedRole = UserRole.patient;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _toggleMode() {
    setState(() {
      _isRegister = !_isRegister;
      _formKey.currentState?.reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authState = ref.watch(authProvider);

    ref.listen(authProvider, (_, next) {
      next.whenData((state) {
        if (state is Authenticated) {
          if (state.user.fullName.isEmpty) {
            context.go('/profile-setup');
          } else {
            context.go('/dashboard');
          }
        }
      });
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 40),
                  _buildHeader(l10n),
                  const SizedBox(height: 32),
                  Expanded(
                    child: Form(
                      key: _formKey,
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildErrorBanner(authState.valueOrNull, l10n),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              child: _isRegister
                                  ? _buildRoleSelector(l10n)
                                  : const SizedBox.shrink(),
                            ),
                            if (_isRegister) const SizedBox(height: 20),
                            FigmaInputField(
                              controller: _emailController,
                              label: l10n.auth_email,
                              hint: l10n.auth_emailPlaceholder,
                              prefixIcon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              borderRadius: 12,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 14,
                                horizontal: 16,
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return l10n.validation_required;
                                }
                                if (!_isValidEmail(value.trim())) {
                                  return l10n.validation_invalidEmail;
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),
                            FigmaInputField(
                              controller: _passwordController,
                              label: l10n.auth_password,
                              hint: l10n.auth_passwordPlaceholder,
                              prefixIcon: Icons.lock_outline,
                              textInputAction: TextInputAction.done,
                              obscureText: _obscurePassword,
                              borderRadius: 12,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 14,
                                horizontal: 16,
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: AppColors.textSecondary,
                                  size: 22,
                                ),
                                onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return l10n.validation_required;
                                }
                                if (_isRegister) {
                                  return _validatePassword(value, l10n);
                                }
                                return null;
                              },
                              onFieldSubmitted: (_) => _submit(),
                            ),
                            if (!_isRegister)
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: _onForgotPassword,
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.regulated,
                                    padding: EdgeInsets.zero,
                                    minimumSize: const Size(0, 36),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: Text(l10n.auth_forgotPassword),
                                ),
                              ),
                            if (_isRegister) const SizedBox(height: 8),
                            const SizedBox(height: 24),
                            FigmaGradientButton(
                              label: _isRegister
                                  ? l10n.auth_signUp
                                  : l10n.auth_signIn,
                              borderRadius: 12,
                              isLoading: _isLoading(authState.valueOrNull),
                              onPressed: _isLoading(authState.valueOrNull)
                                  ? null
                                  : _submit,
                            ),
                            const SizedBox(height: 24),
                            _buildDivider(l10n),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: FigmaSocialButton(
                                    type: FigmaSocialButtonType.google,
                                    label: l10n.auth_google,
                                    borderRadius: 12,
                                    height: 48,
                                    onPressed: _onSocialLogin,
                                  )
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: FigmaSocialButton(
                                    type: FigmaSocialButtonType.apple,
                                    label: l10n.auth_apple,
                                    borderRadius: 12,
                                    height: 48,
                                    onPressed: _onSocialLogin,
                                  )
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            _buildToggleText(l10n),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                  ),
                  _buildFooter(l10n),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(AppLocalizations l10n) {
    return Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              colors: [AppColors.gradientStart, AppColors.gradientEnd],
              begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.gradientStart.withValues(alpha: 0.3),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(
            Icons.waves,
            color: Colors.white,
            size: 32,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.splash_name,
          style: AppTextStyles.headlineLarge.copyWith(
            color: AppColors.textPrimary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(
          _isRegister
              ? l10n.auth_createAccount
              : l10n.auth_welcomeBack,
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildRoleSelector(AppLocalizations l10n) {
    final roles = [
      _RoleOption(
        role: UserRole.patient,
        label: l10n.auth_user,
        description: l10n.auth_role_user_desc,
        icon: Icons.person_outline,
      ),
      _RoleOption(
        role: UserRole.caregiver,
        label: l10n.auth_caregiver,
        description: l10n.auth_role_caregiver_desc,
        icon: Icons.favorite_border,
      ),
      _RoleOption(
        role: UserRole.therapist,
        label: l10n.auth_therapist,
        description: l10n.auth_role_therapist_desc,
        icon: Icons.medical_services_outlined,
      ),
    ];

    final selected = roles.firstWhere((r) => r.role == _selectedRole);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.auth_iAmA,
          style: AppTextStyles.bodyMedium.copyWith(
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: roles.map((option) {
            final isSelected = option.role == _selectedRole;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: option.role == UserRole.therapist ? 0 : 8,
                ),
                child: Material(
                  color: isSelected
                      ? AppColors.regulated
                      : AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: () => setState(() => _selectedRole = option.role),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.regulated
                              : AppColors.cardBorder,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            option.icon,
                            size: 22,
                            color: isSelected
                                ? Colors.white
                                : AppColors.textSecondary,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            option.label,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        Text(
          selected.description,
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildDivider(AppLocalizations l10n) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.cardBorder)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            l10n.auth_orContinueWith,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const Expanded(child: Divider(color: AppColors.cardBorder)),
      ],
    );
  }

  Widget _buildToggleText(AppLocalizations l10n) {
    return Center(
      child: Text.rich(
        TextSpan(
          text: _isRegister
              ? "${l10n.auth_haveAccount} "
              : "${l10n.auth_noAccount} ",
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
          children: [
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: GestureDetector(
                onTap: _toggleMode,
                child: Text(
                  _isRegister ? l10n.auth_signIn : l10n.auth_signUp,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.regulated,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildFooter(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        l10n.auth_termsAgreement,
        style: AppTextStyles.bodySmall.copyWith(
          color: AppColors.textSecondary,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildErrorBanner(AuthState? state, AppLocalizations l10n) {
    if (state is AuthError) {
      final message = _mapErrorCode(state.code, l10n);
      return Column(
        children: [
          Semantics(
            liveRegion: true,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.error),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: AppColors.error),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      message,
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.error),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      );
    }
    return const SizedBox.shrink();
  }

  void _onForgotPassword() {
    // TODO: Wire up forgot-password flow once backend/Figma screen is ready.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Forgot password flow coming soon')),
    );
  }

  void _onSocialLogin() {
    // TODO: Implement Google/Apple sign-in when backend is ready.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Social login coming soon')),
    );
  }

  bool _isLoading(AuthState? state) => state is AuthLoading;

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (_isRegister) {
      ref.read(authProvider.notifier).register(email, password, _selectedRole);
    } else {
      ref.read(authProvider.notifier).login(email, password);
    }
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w\.-]+@[\w\.-]+\.\w+$').hasMatch(email);
  }

  String? _validatePassword(String value, AppLocalizations l10n) {
    if (value.length < 8) return l10n.validation_passwordLength;
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return l10n.validation_passwordUppercase;
    }
    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return l10n.validation_passwordLowercase;
    }
    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return l10n.validation_passwordNumber;
    }
    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>_\-=\[\]\\/]').hasMatch(value)) {
      return l10n.validation_passwordSpecial;
    }
    return null;
  }

  String _mapErrorCode(String code, AppLocalizations l10n) {
    switch (code) {
      case 'auth_error_invalid_credentials':
        return l10n.auth_error_invalid_credentials;
      case 'auth_error_account_locked':
        return l10n.auth_error_account_locked;
      case 'auth_error_invalid_email':
        return l10n.auth_error_invalid_email;
      case 'auth_error_weak_password':
        return l10n.auth_error_weak_password;
      case 'auth_error_email_in_use':
        return l10n.auth_error_email_in_use;
      case 'auth_error_session_expired':
        return l10n.auth_error_session_expired;
      default:
        return l10n.auth_error_generic;
    }
  }
}

class _RoleOption {
  const _RoleOption({
    required this.role,
    required this.label,
    required this.description,
    required this.icon,
  });

  final UserRole role;
  final String label;
  final String description;
  final IconData icon;
}
