import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app_router.dart';
import 'core/l10n/app_localizations.dart';
import 'core/theme/app_theme.dart';
import 'presentation/providers/app_prefs_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const ProviderScope(
      child: SensoNovaApp(),
    ),
  );
}

class SensoNovaApp extends ConsumerWidget {
  const SensoNovaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final prefs = ref.watch(appPrefsProvider).valueOrNull;
    final locale = prefs?.language == AppLanguage.tr
        ? const Locale('tr')
        : const Locale('en');

    return MaterialApp.router(
      title: 'SensoNova',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: prefs?.themeMode ?? ThemeMode.system,
      routerConfig: router,
      // Use device locale until user makes a selection.
      locale: prefs?.language != null ? locale : null,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
    );
  }
}
