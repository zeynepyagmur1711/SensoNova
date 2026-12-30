import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../providers/intervention_log_provider.dart';
import '../../widgets/intervention/intervention_panel.dart';

class ManualSupportScreen extends ConsumerWidget {
  const ManualSupportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final log = ref.watch(interventionLogProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.support_manualTitle),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const InterventionPanel(),
            const SizedBox(height: 24),
            Text(l10n.support_recentCommands, style: AppTextStyles.titleLarge),
            const SizedBox(height: 12),
            log.when(
              data: (entries) => entries.isEmpty
                  ? Text(l10n.support_noCommands)
                  : Column(
                      children: entries.reversed.map((e) {
                        return ListTile(
                          leading: const Icon(Icons.touch_app_outlined),
                          title: Text('${e.commandType} — ${e.deviceId}'),
                          subtitle: Text('${e.startedAt}'),
                          dense: true,
                        );
                      }).toList(),
                    ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => Text(l10n.common_error),
            ),
          ],
        ),
      ),
    );
  }
}
