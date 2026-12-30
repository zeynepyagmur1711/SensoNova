import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/entities/intervention_event.dart';
import '../../providers/intervention_history_provider.dart';
import '../../widgets/figma/figma_badge.dart';
import '../../widgets/figma/figma_card.dart';
import '../../widgets/figma/figma_gradient_info_box.dart';
import '../../widgets/figma/figma_pill_filter.dart';
import '../../widgets/figma/figma_screen_header.dart';

class InterventionHistoryScreen extends ConsumerWidget {
  const InterventionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final historyAsync = ref.watch(filteredInterventionHistoryProvider);
    final selectedFilter = ref.watch(interventionHistoryFilterProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FigmaScreenHeader(
            title: l10n.history_title,
            subtitle: l10n.history_subtitle,
            showBackButton: false,
            trailing: IconButton(
              icon: const Icon(Icons.trending_up, color: Colors.white),
              tooltip: l10n.progress_title,
              onPressed: () => context.push('/progress'),
            ),
          ),
          Expanded(
            child: historyAsync.when(
              data: (events) => CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: _SystemPerformanceSummary(events: events),
                  ),
                  SliverToBoxAdapter(
                    child: FigmaPillFilter<HistoryFilter>(
                      options: [
                        (HistoryFilter.today, l10n.history_filter_today),
                        (HistoryFilter.week, l10n.history_filter_week),
                        (HistoryFilter.month, l10n.history_filter_month),
                      ],
                      selected: selectedFilter,
                      onSelected: (filter) => ref
                          .read(interventionHistoryFilterProvider.notifier)
                          .state = filter,
                    ),
                  ),
                  if (events.isEmpty)
                    SliverFillRemaining(
                      child: _EmptyState(l10n: l10n),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.all(16),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (_, index) => _CycleCard(
                            event: events[index],
                            onTap: () => context.push(
                              '/history/detail',
                              extra: events[index],
                            ),
                          ),
                          childCount: events.length,
                        ),
                      ),
                    ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: _EducationalNote(),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: _DisclaimerFooter(l10n: l10n),
                  ),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => Center(
                child: Text(
                  l10n.history_loadError,
                  style: AppTextStyles.bodyMedium,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SystemPerformanceSummary extends StatelessWidget {
  const _SystemPerformanceSummary({required this.events});

  final List<InterventionEvent> events;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final successful = events
        .where((e) => e.outcomeStatus == InterventionOutcome.improved)
        .length;
    final partial = events
        .where((e) => e.outcomeStatus == InterventionOutcome.partial)
        .length;
    final withEffectiveness =
        events.where((e) => e.effectivenessPct != null).toList();
    final avg = withEffectiveness.isEmpty
        ? 0
        : withEffectiveness
                .map((e) => e.effectivenessPct!)
                .fold<double>(0, (a, b) => a + b) /
            withEffectiveness.length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: FigmaCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.history_systemPerformance,
              style: AppTextStyles.titleLarge.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _StatBox(
                  label: l10n.history_successful,
                  value: '$successful',
                  color: AppColors.success,
                ),
                const SizedBox(width: 12),
                _StatBox(
                  label: l10n.history_partial,
                  value: '$partial',
                  color: AppColors.mildElevated,
                ),
                const SizedBox(width: 12),
                _StatBox(
                  label: l10n.history_avgSuccess,
                  value: '${avg.round()}%',
                  color: AppColors.gradientStart,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: AppTextStyles.headlineSmall.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _CycleCard extends StatelessWidget {
  const _CycleCard({required this.event, required this.onTap});

  final InterventionEvent event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final severity = _deriveSeverity(event);
    final interpretation = _deriveInterpretation(l10n, event);
    final outcome = _deriveOutcome(l10n, event);
    final severityColor = _severityColor(severity);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: FigmaCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _CycleHeader(
              event: event,
              severity: severity,
              l10n: l10n,
            ),
            const SizedBox(height: 16),
            _CycleStep(
              icon: Icons.error_outline,
              iconColor: severityColor,
              label: l10n.history_detectedIssue,
              title: _detectionIssue(l10n, event),
              subtitle: _detectionMetrics(l10n, event),
            ),
            const _StepConnector(color: AppColors.gradientStart),
            _CycleStep(
              icon: Icons.psychology_outlined,
              iconColor: AppColors.gradientStart,
              label: l10n.history_systemInterpretation,
              title: interpretation.pattern,
              subtitle: interpretation.reasoning,
              titleColor: AppColors.gradientStart,
            ),
            const _StepConnector(color: AppColors.supportActive),
            _CycleStep(
              icon: Icons.bolt,
              iconColor: AppColors.supportActive,
              label: l10n.history_interventionApplied,
              title: event.interventionType,
              chips: event.modalities,
              footer:
                  '${l10n.history_duration}: ${_formatDuration(l10n, event.durationSec)} • ${l10n.history_intensity}: ${_intensityLabel(l10n, event.intensity)}',
            ),
            _StepConnector(color: outcome.color),
            _CycleStep(
              icon: outcome.icon,
              iconColor: outcome.color,
              label: l10n.history_outcome,
              title: outcome.label,
              titleColor: outcome.color,
              trailing: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${event.effectivenessPct?.round() ?? 0}%',
                    style: AppTextStyles.headlineSmall.copyWith(
                      color: outcome.color,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    l10n.history_effective,
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              footer: event.recoveryTimeSec != null
                  ? '${l10n.history_recoveryTime}: ${_formatDuration(l10n, event.recoveryTimeSec!)}'
                  : null,
              subtitle: outcome.details,
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: AppColors.cardBorder),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      l10n.history_viewDetailedAnalysis,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.gradientStart,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward,
                      size: 16,
                      color: AppColors.gradientStart,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CycleHeader extends StatelessWidget {
  const _CycleHeader({
    required this.event,
    required this.severity,
    required this.l10n,
  });

  final InterventionEvent event;
  final String severity;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.gradientStart.withValues(alpha: 0.05),
            AppColors.gradientEnd.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.cardBorder.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _timeAgo(l10n, event.detectedAt),
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatTime(event.detectedAt),
                  style: AppTextStyles.bodyLarge.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          FigmaBadge(
            label: _localizedSeverity(l10n, severity),
            color: _severityColor(severity),
          ),
        ],
      ),
    );
  }
}

class _CycleStep extends StatelessWidget {
  const _CycleStep({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.title,
    this.titleColor,
    this.subtitle,
    this.chips,
    this.footer,
    this.trailing,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String title;
  final Color? titleColor;
  final String? subtitle;
  final List<String>? chips;
  final String? footer;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    title,
                    style: AppTextStyles.bodyLarge.copyWith(
                      fontWeight: FontWeight.w700,
                      color: titleColor ?? AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
        if (subtitle != null)
          Padding(
            padding: const EdgeInsets.only(left: 52, top: 6),
            child: Text(
              subtitle!,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        if (chips != null && chips!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 52, top: 10),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: chips!
                  .map((chip) => FigmaBadge(
                        label: chip,
                        color: AppColors.supportActive,
                      ))
                  .toList(),
            ),
          ),
        if (footer != null)
          Padding(
            padding: const EdgeInsets.only(left: 52, top: 8),
            child: Text(
              footer!,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
      ],
    );
  }
}

class _StepConnector extends StatelessWidget {
  const _StepConnector({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 20, top: 8, bottom: 8),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Container(
              height: 24,
              margin: const EdgeInsets.only(left: 4),
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: AppColors.cardBorder,
                    style: BorderStyle.solid,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EducationalNote extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FigmaGradientInfoBox(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.psychology_outlined,
            color: AppColors.info,
            size: 28,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.history_educationalTitle,
                  style: AppTextStyles.titleLarge.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.history_educationalBody,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history,
              size: 64,
              color: AppColors.textDisabled,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.history_empty,
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _DisclaimerFooter extends StatelessWidget {
  const _DisclaimerFooter({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Text(
        l10n.dashboard_disclaimer,
        style: AppTextStyles.bodySmall.copyWith(
          color: AppColors.textSecondary,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

// --- Derived data helpers ---------------------------------------------------

String _deriveSeverity(InterventionEvent event) {
  final markers = event.detectionMarkers;
  if (markers.length >= 3 || event.intensity >= 70) return 'significant';
  if (markers.length == 2 || event.intensity >= 50) return 'moderate';
  return 'mild';
}

Color _severityColor(String severity) {
  switch (severity) {
    case 'significant':
      return AppColors.error;
    case 'moderate':
      return AppColors.mildElevated;
    case 'mild':
    default:
      return AppColors.warning;
  }
}

String _localizedSeverity(AppLocalizations l10n, String severity) {
  switch (severity) {
    case 'significant':
      return l10n.history_severity_significant;
    case 'moderate':
      return l10n.history_severity_moderate;
    case 'mild':
    default:
      return l10n.history_severity_mild;
  }
}

({String pattern, String reasoning}) _deriveInterpretation(
  AppLocalizations l10n,
  InterventionEvent event,
) {
  final markers = event.detectionMarkers;
  if (markers.contains('emg_spike') && markers.contains('hr_elevation')) {
    return (
      pattern: l10n.history_pattern_acuteStress,
      reasoning: l10n.history_reasoning_acuteStress,
    );
  }
  if (markers.contains('emg_spike') && markers.contains('motion_spike')) {
    return (
      pattern: l10n.history_pattern_sensoryOverload,
      reasoning: l10n.history_reasoning_sensoryOverload,
    );
  }
  if (markers.contains('gsr_elevation')) {
    return (
      pattern: l10n.history_pattern_environmental,
      reasoning: l10n.history_reasoning_environmental,
    );
  }
  return (
    pattern: l10n.history_pattern_earlyDysregulation,
    reasoning: l10n.history_reasoning_earlyDysregulation,
  );
}

({String label, String details, Color color, IconData icon}) _deriveOutcome(
  AppLocalizations l10n,
  InterventionEvent event,
) {
  switch (event.outcomeStatus) {
    case InterventionOutcome.improved:
      return (
        label: event.recoveryTimeSec != null && event.recoveryTimeSec! < 300
            ? l10n.history_outcome_quickRecovery
            : l10n.history_outcome_successfulReturn,
        details: l10n.history_outcome_improvedDetail,
        color: AppColors.success,
        icon: Icons.check_circle_outline,
      );
    case InterventionOutcome.partial:
      return (
        label: l10n.history_outcome_partialRecovery,
        details: l10n.history_outcome_partialDetail,
        color: AppColors.mildElevated,
        icon: Icons.remove_circle_outline,
      );
    case InterventionOutcome.noChange:
      return (
        label: l10n.history_outcome_noChangeLabel,
        details: l10n.history_outcome_noChangeDetail,
        color: AppColors.textDisabled,
        icon: Icons.cancel_outlined,
      );
    case null:
      return (
        label: l10n.history_outcome_pending,
        details: l10n.history_outcome_pendingDetail,
        color: AppColors.textDisabled,
        icon: Icons.help_outline,
      );
  }
}

String _detectionIssue(AppLocalizations l10n, InterventionEvent event) {
  final markers = event.detectionMarkers;
  if (markers.contains('emg_spike') && markers.contains('hr_elevation')) {
    return l10n.history_issue_emgHr;
  }
  if (markers.contains('emg_spike') && markers.contains('motion_spike')) {
    return l10n.history_issue_emgMotion;
  }
  if (markers.contains('gsr_elevation')) {
    return l10n.history_issue_gsr;
  }
  return l10n.history_issue_fallback;
}

String _detectionMetrics(AppLocalizations l10n, InterventionEvent event) {
  final baseEmg = 30;
  final baseHr = 68;
  final emgIncrease = (event.intensity * 1.5).round();
  final hrIncrease = (event.intensity * 0.4).round();
  return '${l10n.history_metric_emg(baseEmg + emgIncrease, emgIncrease)} • ${l10n.history_metric_hr(baseHr + hrIncrease, hrIncrease)}';
}

String _intensityLabel(AppLocalizations l10n, int intensity) {
  if (intensity < 40) return l10n.history_interventionIntensity_light;
  if (intensity < 70) return l10n.history_interventionIntensity_moderate;
  return l10n.history_interventionIntensity_firm;
}

String _formatDuration(AppLocalizations l10n, int seconds) {
  if (seconds < 60) return '$seconds ${l10n.history_secondsShort}';
  final min = seconds / 60;
  if (min == min.roundToDouble()) return '${min.round()} ${l10n.history_minutesShort}';
  return '${min.toStringAsFixed(1)} ${l10n.history_minutesShort}';
}

String _formatTime(DateTime dt) {
  final local = dt.toLocal();
  final hour = local.hour;
  final minute = local.minute.toString().padLeft(2, '0');
  final period = hour >= 12 ? 'PM' : 'AM';
  final displayHour = hour == 0
      ? 12
      : hour > 12
          ? hour - 12
          : hour;
  return '$displayHour:$minute $period';
}

String _timeAgo(AppLocalizations l10n, DateTime dt) {
  final diff = DateTime.now().difference(dt);
  if (diff.inMinutes < 60) return l10n.time_minutesAgo(diff.inMinutes);
  if (diff.inHours < 24) return l10n.time_hoursAgo(diff.inHours);
  if (diff.inDays == 1) return l10n.history_time_yesterday;
  return l10n.time_daysAgo(diff.inDays);
}
