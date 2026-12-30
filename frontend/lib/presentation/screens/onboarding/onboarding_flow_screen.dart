import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../providers/app_prefs_provider.dart';
import '../../widgets/figma/figma_gradient_button.dart';

// Screen-local page index; each ProviderScope instance gets its own counter.
final onboardingPageProvider = StateProvider<int>((ref) => 0);

class _PageData {
  final IconData icon;
  final String title;
  final String desc;
  final List<Color> gradientColors;

  const _PageData({
    required this.icon,
    required this.title,
    required this.desc,
    required this.gradientColors,
  });
}

List<_PageData> _pages(AppLocalizations l10n) => [
      _PageData(
        icon: Icons.waves,
        title: l10n.onboarding_welcome_title,
        desc: l10n.onboarding_welcome_desc,
        gradientColors: const [AppColors.gradientStart, AppColors.gradientEnd],
      ),
      _PageData(
        icon: Icons.monitor_heart_outlined,
        title: l10n.onboarding_monitoring_title,
        desc: l10n.onboarding_monitoring_desc,
        gradientColors: const [AppColors.gradientEnd, Color(0xFF7FA3BC)],
      ),
      _PageData(
        icon: Icons.psychology_outlined,
        title: l10n.onboarding_detection_title,
        desc: l10n.onboarding_detection_desc,
        gradientColors: const [AppColors.supportActive, Color(0xFFA8C5DA)],
      ),
      _PageData(
        icon: Icons.auto_awesome,
        title: l10n.onboarding_support_title,
        desc: l10n.onboarding_support_desc,
        gradientColors: const [Color(0xFF7FA3BC), AppColors.gradientStart],
      ),
    ];

class OnboardingFlowScreen extends ConsumerStatefulWidget {
  const OnboardingFlowScreen({super.key});

  @override
  ConsumerState<OnboardingFlowScreen> createState() =>
      _OnboardingFlowScreenState();
}

class _OnboardingFlowScreenState extends ConsumerState<OnboardingFlowScreen> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _complete() async {
    await ref.read(appPrefsProvider.notifier).completeOnboarding();
    if (mounted) context.go('/dashboard');
  }

  Future<void> _next(int current, int total) async {
    if (current < total - 1) {
      final next = current + 1;
      ref.read(onboardingPageProvider.notifier).state = next;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      await _complete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currentPage = ref.watch(onboardingPageProvider);
    final pageList = _pages(l10n);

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
          child: Column(
            children: [
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: EdgeInsets.zero,
                  child: Semantics(
                    label: l10n.onboarding_skip,
                    button: true,
                    child: TextButton(
                      onPressed: _complete,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.textSecondary,
                        padding: const EdgeInsets.all(16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        overlayColor: Colors.white.withValues(alpha: 0.5),
                      ),
                      child: Text(
                        l10n.onboarding_skip,
                        style: AppTextStyles.labelLarge,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (i) =>
                      ref.read(onboardingPageProvider.notifier).state = i,
                  itemCount: pageList.length,
                  itemBuilder: (context, i) => _OnboardingPage(
                    data: pageList[i],
                    isActive: i == currentPage,
                  ),
                ),
              ),
              _DotsIndicator(
                count: pageList.length,
                current: currentPage,
                l10n: l10n,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                child: FigmaGradientButton(
                  label: currentPage == pageList.length - 1
                      ? l10n.onboarding_getStarted
                      : l10n.onboarding_continue,
                  onPressed: () => _next(currentPage, pageList.length),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DotsIndicator extends StatelessWidget {
  const _DotsIndicator({
    required this.count,
    required this.current,
    required this.l10n,
  });

  final int count;
  final int current;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(count, (i) {
          final isCurrent = i == current;
          final isCompleted = i < current;
          return Semantics(
            label: l10n.onboarding_pageIndicator(i + 1, count),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: isCurrent ? 32 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: isCurrent
                    ? AppColors.regulated
                    : isCompleted
                        ? AppColors.gradientStart
                        : AppColors.cardBorder,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _OnboardingPage extends StatefulWidget {
  const _OnboardingPage({required this.data, required this.isActive});

  final _PageData data;
  final bool isActive;

  @override
  State<_OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<_OnboardingPage>
    with TickerProviderStateMixin {
  late final AnimationController _entryController;
  late final AnimationController _pulseController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;
  bool _entryStarted = false;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _entryController,
      curve: Curves.easeOut,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.1, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _entryController,
      curve: Curves.easeOut,
    ));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.isActive && !_entryStarted) {
      _entryStarted = true;
      _startEntryAnimation(context);
    }
    _maybeStartPulse(context);
  }

  @override
  void didUpdateWidget(covariant _OnboardingPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _entryStarted = true;
      _startEntryAnimation(context);
    }
  }

  bool _disableAnimations(BuildContext context) =>
      MediaQuery.of(context).disableAnimations;

  @override
  void dispose() {
    _entryController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _startEntryAnimation(BuildContext context) {
    if (_disableAnimations(context)) {
      _entryController.value = 1.0;
    } else {
      _entryController.forward(from: 0);
    }
  }

  void _maybeStartPulse(BuildContext context) {
    if (_disableAnimations(context)) {
      _pulseController.stop();
    } else if (!_pulseController.isAnimating) {
      _pulseController.repeat();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildIllustration(),
          const SizedBox(height: 48),
          FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: Text(
                widget.data.title,
                style: AppTextStyles.headlineLarge.copyWith(
                  color: const Color(0xFF1A1D2E),
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const SizedBox(height: 16),
          FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: Text(
                widget.data.desc,
                style: AppTextStyles.bodyLarge.copyWith(
                  color: const Color(0xFF6B7280),
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIllustration() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.85, end: 1.0).animate(
          CurvedAnimation(parent: _entryController, curve: Curves.easeOut),
        ),
        child: SizedBox(
          width: 128,
          height: 128,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Positioned(
                left: -16,
                top: -16,
                right: -16,
                bottom: -16,
                child: _buildPulse(),
              ),
              Container(
                width: 128,
                height: 128,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    colors: widget.data.gradientColors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: widget.data.gradientColors[0]
                          .withValues(alpha: 0.25),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.2),
                          width: 4,
                        ),
                      ),
                    ),
                    Icon(
                      widget.data.icon,
                      size: 56,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPulse() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final t = _pulseController.value;
        final sine = 1 - (t * 2 - 1).abs(); // 0 -> 1 -> 0
        final scale = 1.0 + (0.1 * sine);
        final opacity = 0.2 * (1 - sine);
        return Transform.scale(
          scale: scale,
          child: Opacity(
            opacity: opacity,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(24),
              ),
            ),
          ),
        );
      },
    );
  }
}
