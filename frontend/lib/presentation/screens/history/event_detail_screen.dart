import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/entities/intervention_event.dart';
import '../../widgets/figma/figma_badge.dart';
import '../../widgets/figma/figma_card.dart';
import '../../widgets/figma/figma_icon_container.dart';
import '../../widgets/figma/figma_screen_header.dart';

class EventDetailScreen extends StatelessWidget {
  const EventDetailScreen({super.key, required this.event});

  final InterventionEvent event;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            FigmaScreenHeader(
              title: l10n.event_detail_title,
              subtitle: l10n.event_detail_subtitle,
              showBackButton: true,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _EventHeaderCard(event: event),
                  const SizedBox(height: 16),
                  _PatternCard(event: event),
                  const SizedBox(height: 16),
                  _InterventionCard(event: event),
                  const SizedBox(height: 16),
                  _OutcomeCard(event: event),
                  const SizedBox(height: 16),
                  const _FeedbackCard(),
                  const SizedBox(height: 8),
                  Text(
                    l10n.dashboard_disclaimer,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EventHeaderCard extends StatelessWidget {
  const _EventHeaderCard({required this.event});

  final InterventionEvent event;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (severityLabel, severityColor) = _severity(context);
    final durationMinutes = (event.durationSec / 60).ceil();
    final recoveryMinutes = event.recoveryTimeSec != null
        ? (event.recoveryTimeSec! / 60).ceil()
        : null;

    return FigmaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 16,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _formatDate(context, event.detectedAt),
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _formatTime(context, event.detectedAt),
                      style: AppTextStyles.headlineSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${l10n.event_detail_eventId}: ${event.id}',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              FigmaBadge(
                label: severityLabel,
                color: severityColor,
                icon: Icons.warning_amber_rounded,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 1,
            color: AppColors.cardBorder.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _MetricBox(
                  label: l10n.event_detail_duration,
                  value: '$durationMinutes ${l10n.event_detail_minutes}',
                ),
              ),
              Expanded(
                child: _MetricBox(
                  label: l10n.event_detail_recovery,
                  value: recoveryMinutes != null
                      ? '$recoveryMinutes ${l10n.event_detail_minutes}'
                      : '-',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  (String, Color) _severity(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (event.intensity < 40) {
      return (l10n.event_detail_severity_low, AppColors.success);
    }
    if (event.intensity < 75) {
      return (l10n.event_detail_severity_moderate, AppColors.warning);
    }
    return (l10n.event_detail_severity_high, AppColors.error);
  }
}

class _MetricBox extends StatelessWidget {
  const _MetricBox({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTextStyles.headlineSmall,
        ),
      ],
    );
  }
}

class _PatternCard extends StatelessWidget {
  const _PatternCard({required this.event});

  final InterventionEvent event;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return FigmaCard(
      backgroundColor: AppColors.warning.withValues(alpha: 0.05),
      borderColor: AppColors.warning.withValues(alpha: 0.2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FigmaIconContainer(
                icon: Icons.bar_chart_outlined,
                color: AppColors.warning,
                size: 44,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.event_detail_detectedPattern,
                  style: AppTextStyles.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: event.detectionMarkers.isEmpty
                ? [Text('-', style: AppTextStyles.bodyMedium)]
                : event.detectionMarkers
                    .map(
                      (marker) => FigmaBadge(
                        label: marker,
                        color: AppColors.warning,
                      ),
                    )
                    .toList(),
          ),
        ],
      ),
    );
  }
}

class _InterventionCard extends StatelessWidget {
  const _InterventionCard({required this.event});

  final InterventionEvent event;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final durationMinutes = (event.durationSec / 60).ceil();

    return FigmaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FigmaIconContainer(
                icon: Icons.bolt_outlined,
                color: AppColors.gradientStart,
                size: 40,
              ),
              const SizedBox(width: 12),
              Text(
                l10n.event_detail_intervention,
                style: AppTextStyles.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _MiniStat(
                  label: l10n.event_detail_type,
                  value: event.interventionType,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MiniStat(
                  label: l10n.event_detail_duration,
                  value: '$durationMinutes ${l10n.event_detail_minutes}',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MiniStat(
                  label: l10n.event_detail_intensity,
                  value: '${event.intensity}%',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FigmaCard(
            backgroundColor: AppColors.info.withValues(alpha: 0.05),
            borderColor: AppColors.info.withValues(alpha: 0.2),
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline,
                  size: 18,
                  color: AppColors.info,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.event_detail_interventionInfo,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: event.modalities
                .map(
                  (modality) => FigmaBadge(
                    label: modality,
                    color: AppColors.gradientStart,
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return FigmaCard(
      backgroundColor: AppColors.surfaceVariant,
      borderColor: AppColors.surfaceVariant,
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _OutcomeCard extends StatelessWidget {
  const _OutcomeCard({required this.event});

  final InterventionEvent event;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final outcome = event.outcomeStatus;
    final effectiveness = event.effectivenessPct;
    final recovery = event.recoveryTimeSec;

    return FigmaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FigmaIconContainer(
                icon: Icons.trending_up_outlined,
                color: AppColors.success,
                size: 40,
              ),
              const SizedBox(width: 12),
              Text(
                l10n.event_detail_results,
                style: AppTextStyles.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 16),
          _DetailRow(
            label: l10n.event_detail_outcome,
            value: outcome != null
                ? _outcomeLabel(context, outcome)
                : l10n.history_unknown,
          ),
          if (effectiveness != null)
            _DetailRow(
              label: l10n.event_detail_effectiveness,
              value: '${effectiveness.round()}%',
            ),
          if (recovery != null)
            _DetailRow(
              label: l10n.history_recoveryTime,
              value: '$recovery ${l10n.time_seconds}',
            ),
          if (outcome == InterventionOutcome.improved) ...[
            const SizedBox(height: 12),
            FigmaCard(
              backgroundColor: AppColors.success.withValues(alpha: 0.05),
              borderColor: AppColors.success.withValues(alpha: 0.2),
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 18,
                    color: AppColors.success,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.intervention_improved,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.success,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _outcomeLabel(BuildContext context, InterventionOutcome outcome) {
    final l10n = AppLocalizations.of(context)!;
    switch (outcome) {
      case InterventionOutcome.improved:
        return l10n.history_outcome_improved;
      case InterventionOutcome.partial:
        return l10n.history_outcome_partial;
      case InterventionOutcome.noChange:
        return l10n.history_outcome_noChange;
    }
  }
}

class _FeedbackCard extends StatefulWidget {
  const _FeedbackCard();

  @override
  State<_FeedbackCard> createState() => _FeedbackCardState();
}

class _FeedbackCardState extends State<_FeedbackCard> {
  final _controller = TextEditingController();
  bool _submitted = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return FigmaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FigmaIconContainer(
                icon: Icons.chat_bubble_outline,
                color: AppColors.textSecondary,
                size: 40,
              ),
              const SizedBox(width: 12),
              Text(
                l10n.event_detail_feedback,
                style: AppTextStyles.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (!_submitted) ...[
            TextField(
              controller: _controller,
              maxLines: 3,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: l10n.event_detail_feedbackHint,
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _controller.text.trim().isEmpty ? null : _submit,
                child: Text(l10n.event_detail_submitFeedback),
              ),
            ),
          ] else
            FigmaCard(
              backgroundColor: AppColors.success.withValues(alpha: 0.05),
              borderColor: AppColors.success.withValues(alpha: 0.2),
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 32,
                    color: AppColors.success,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.event_detail_feedbackThanks,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.success,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  void _submit() {
    if (_controller.text.trim().isNotEmpty) {
      setState(() => _submitted = true);
    }
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}

String _formatDate(BuildContext context, DateTime dt) {
  final locale = Localizations.localeOf(context).languageCode;
  return DateFormat.yMMMMd(locale).format(dt);
}

String _formatTime(BuildContext context, DateTime dt) {
  final locale = Localizations.localeOf(context).languageCode;
  return DateFormat.jm(locale).format(dt);
}
