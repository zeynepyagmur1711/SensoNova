import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/entities/appointment.dart';
import '../../providers/appointments_provider.dart';
import '../../widgets/figma/figma_avatar.dart';
import '../../widgets/figma/figma_badge.dart';
import '../../widgets/figma/figma_card.dart';

class AppointmentsScreen extends ConsumerWidget {
  const AppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appointmentsAsync = ref.watch(filteredAppointmentsProvider);
    final selectedTab = ref.watch(appointmentTabProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _Header(selectedTab: selectedTab),
            Expanded(
              child: appointmentsAsync.when(
                data: (appointments) => appointments.isEmpty
                    ? _EmptyState(tab: selectedTab)
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: appointments.length,
                        itemBuilder: (_, index) => _AppointmentCard(
                          appointment: appointments[index],
                          selectedTab: selectedTab,
                        ),
                      ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => const _ErrorState(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.selectedTab});

  final AppointmentTab selectedTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.gradientStart, AppColors.gradientEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios,
                      color: Colors.white,
                    ),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  Expanded(
                    child: Text(
                      l10n.appointments_title,
                      style: AppTextStyles.headlineMedium.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const _AddButton(),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                l10n.appointments_subtitle,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
              const SizedBox(height: 16),
              _TabFilter(
                selected: selectedTab,
                onSelected: (tab) {
                  ref.read(appointmentTabProvider.notifier).state = tab;
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.2),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          // TODO: navigate to add-appointment flow when available.
        },
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }
}

class _TabFilter extends StatelessWidget {
  const _TabFilter({
    required this.selected,
    required this.onSelected,
  });

  final AppointmentTab selected;
  final ValueChanged<AppointmentTab> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final options = <(AppointmentTab, String)>[
      (AppointmentTab.upcoming, l10n.appointments_upcoming),
      (AppointmentTab.past, l10n.appointments_past),
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: options.map((item) {
          final (tab, label) = item;
          final isSelected = selected == tab;

          return Expanded(
            child: Material(
              color: isSelected ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                onTap: () => onSelected(tab),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  alignment: Alignment.center,
                  child: Text(
                    label,
                    style: AppTextStyles.labelLarge.copyWith(
                      color: isSelected
                          ? AppColors.gradientStart
                          : Colors.white.withValues(alpha: 0.9),
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard({
    required this.appointment,
    required this.selectedTab,
  });

  final Appointment appointment;
  final AppointmentTab selectedTab;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (name, role) = _parseTitle(appointment.title, l10n);
    final daysUntil = _daysUntil(appointment.startAt);
    final isPast = selectedTab == AppointmentTab.past;
    final durationMinutes =
        appointment.endAt.difference(appointment.startAt).inMinutes;

    return FigmaCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FigmaAvatar(
                size: 40,
                icon: Icons.person_outline,
                showCamera: false,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: AppTextStyles.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      role,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              _StatusBadge(
                isPast: isPast,
                daysUntil: daysUntil,
              ),
            ],
          ),
          const SizedBox(height: 12),
          FigmaBadge(
            label: role,
            color: AppColors.gradientStart,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _InfoRow(
                  icon: Icons.calendar_today_outlined,
                  text: _formatDate(context, appointment.startAt, l10n),
                ),
              ),
              Expanded(
                child: _InfoRow(
                  icon: Icons.schedule_outlined,
                  text:
                      '${_formatTime(context, appointment.startAt)} (${durationMinutes.toString()} ${l10n.appointments_minutes})',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _LocationRow(appointment: appointment),
          if (appointment.notes != null && appointment.notes!.isNotEmpty) ...[
            const SizedBox(height: 12),
            _NotesPreview(notes: appointment.notes!),
          ],
          const SizedBox(height: 12),
          _ActionFooter(isPast: isPast),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.isPast,
    required this.daysUntil,
  });

  final bool isPast;
  final int daysUntil;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (isPast) {
      return FigmaBadge(
        label: l10n.appointments_completed,
        color: AppColors.textSecondary,
      );
    }

    if (daysUntil > 3) {
      return const SizedBox.shrink();
    }

    final label = daysUntil == 0
        ? l10n.appointments_today
        : daysUntil == 1
            ? l10n.appointments_tomorrow
            : l10n.appointments_daysUntil(daysUntil);

    return FigmaBadge(
      label: label,
      color: AppColors.info,
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: AppColors.textSecondary,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.bodyMedium,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _LocationRow extends StatelessWidget {
  const _LocationRow({required this.appointment});

  final Appointment appointment;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = appointment.isVirtual
        ? AppColors.regulated
        : AppColors.gradientStart;

    return Row(
      children: [
        Icon(
          appointment.isVirtual ? Icons.videocam_outlined : Icons.place_outlined,
          size: 18,
          color: color,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            appointment.isVirtual
                ? l10n.appointments_virtualSession
                : appointment.locationOrLink ?? l10n.appointments_inPerson,
            style: AppTextStyles.bodyMedium,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        FigmaBadge(
          label: appointment.isVirtual
              ? l10n.appointments_online
              : l10n.appointments_inPerson,
          color: color,
        ),
      ],
    );
  }
}

class _NotesPreview extends StatelessWidget {
  const _NotesPreview({required this.notes});

  final String notes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return FigmaCard(
      backgroundColor: AppColors.surfaceVariant,
      borderColor: AppColors.surfaceVariant,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.appointments_sessionNotes,
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            notes,
            style: AppTextStyles.bodyMedium,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _ActionFooter extends StatelessWidget {
  const _ActionFooter({required this.isPast});

  final bool isPast;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: AppColors.cardBorder.withValues(alpha: 0.5),
          ),
        ),
      ),
      child: isPast
          ? Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.appointments_completed,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                InkWell(
                  onTap: () {
                    // TODO: open appointment detail when available.
                  },
                  child: Row(
                    children: [
                      Text(
                        l10n.appointments_viewDetails,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.gradientStart,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        color: AppColors.gradientStart,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ],
            )
          : const Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(
                  Icons.chevron_right,
                  color: AppColors.textSecondary,
                  size: 24,
                ),
              ],
            ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.tab});

  final AppointmentTab tab;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isUpcoming = tab == AppointmentTab.upcoming;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surfaceVariant,
              ),
              child: Icon(
                Icons.event_busy_outlined,
                size: 32,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isUpcoming
                  ? l10n.appointments_empty_upcoming_title
                  : l10n.appointments_empty_past_title,
              style: AppTextStyles.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              isUpcoming
                  ? l10n.appointments_empty_upcoming_subtitle
                  : l10n.appointments_empty_past_subtitle,
              style: AppTextStyles.bodyMedium.copyWith(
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

class _ErrorState extends StatelessWidget {
  const _ErrorState();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          l10n.appointments_loadError,
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

(String, String) _parseTitle(String title, AppLocalizations l10n) {
  final parts = title.split(RegExp(r'\s*[-–—]\s*'));
  if (parts.length >= 2) {
    return (parts.last.trim(), parts.first.trim());
  }
  return (title, l10n.appointments_defaultRole);
}

int _daysUntil(DateTime startAt) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final start = DateTime(startAt.year, startAt.month, startAt.day);
  return start.difference(today).inDays;
}

String _formatDate(BuildContext context, DateTime dt, AppLocalizations l10n) {
  final days = _daysUntil(dt);
  if (days == 0) return l10n.appointments_today;
  if (days == 1) return l10n.appointments_tomorrow;

  final locale = Localizations.localeOf(context).languageCode;
  return DateFormat.MMMEd(locale).format(dt);
}

String _formatTime(BuildContext context, DateTime dt) {
  final locale = Localizations.localeOf(context).languageCode;
  return DateFormat.Hm(locale).format(dt);
}
