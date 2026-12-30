import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:sensonova_mobile/core/l10n/app_localizations.dart';
import 'package:sensonova_mobile/presentation/screens/onboarding/language_selection_screen.dart';
import 'package:sensonova_mobile/presentation/providers/app_prefs_provider.dart';
import 'package:sensonova_mobile/presentation/widgets/figma/figma_gradient_button.dart';

// ---------------------------------------------------------------------------
// Mock notifier — no platform channel calls to flutter_secure_storage.
// ---------------------------------------------------------------------------
class _MockPrefsNotifier extends AppPrefsNotifier {
  _MockPrefsNotifier(this._initial);
  final AppPrefs _initial;
  // Side-effect tracker — more reliable than reading AsyncNotifier.state
  // from outside the container after navigation disposes the widget.
  AppLanguage? setLanguageCalledWith;

  @override
  Future<AppPrefs> build() async => _initial;

  @override
  Future<void> setLanguage(AppLanguage lang) async {
    setLanguageCalledWith = lang;
    final cur = state.valueOrNull ?? const AppPrefs();
    state = AsyncData(
        AppPrefs(language: lang, onboardingCompleted: cur.onboardingCompleted));
  }

  @override
  Future<void> completeOnboarding() async {}
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

/// Minimal router so context.go() works during tests.
GoRouter _testRouter({required Widget home}) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (_, __) => home),
      GoRoute(
          path: '/dashboard',
          builder: (_, __) =>
              const Scaffold(body: Text('Dashboard'))),
      GoRoute(
          path: '/onboarding',
          builder: (_, __) =>
              const Scaffold(body: Text('Onboarding'))),
      GoRoute(
          path: '/language-select',
          builder: (_, __) => const LanguageSelectionScreen()),
    ],
  );
}

Widget _buildApp({AppPrefs? prefs, Locale? locale}) {
  final notifier = _MockPrefsNotifier(prefs ?? const AppPrefs());
  return ProviderScope(
    overrides: [
      appPrefsProvider.overrideWith(() => notifier),
    ],
    child: MaterialApp.router(
      routerConfig: _testRouter(home: const LanguageSelectionScreen()),
      locale: locale ?? const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------
void main() {
  group('LanguageSelectionScreen — A1', () {
    testWidgets('renders bilingual title and subtitle', (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pump();

      expect(find.text('Choose Your Language'), findsOneWidget);
      expect(find.text('Dilinizi Seçin'), findsOneWidget);
    });

    testWidgets('shows both language options with sublabels', (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pump();

      expect(find.text('English'), findsOneWidget);
      expect(find.text('Türkçe'), findsOneWidget);
      expect(find.text('United States'), findsOneWidget);
      expect(find.text('Türkiye'), findsOneWidget);
    });

    testWidgets('continue button is enabled by default (English selected)',
        (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pump();

      final btn = tester.widget<FigmaGradientButton>(find.byType(FigmaGradientButton));
      expect(btn.onPressed, isNotNull);
      expect(find.text('Continue'), findsOneWidget);
    });

    testWidgets('tapping Türkçe shows Turkish continue label', (tester) async {
      await tester.pumpWidget(_buildApp(locale: const Locale('tr')));
      await tester.pump();

      await tester.tap(find.text('Türkçe'));
      await tester.pump();

      final btn = tester.widget<FigmaGradientButton>(find.byType(FigmaGradientButton));
      expect(btn.onPressed, isNotNull);
      expect(find.text('Devam Et'), findsOneWidget);
    });

    testWidgets('selecting a language shows checkmark icon', (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pump();

      expect(find.byIcon(Icons.check), findsOneWidget); // English is default

      await tester.tap(find.text('Türkçe'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200)); // animation

      expect(find.byIcon(Icons.check), findsOneWidget);
    });

    testWidgets('tapping continue updates provider language to English',
        (tester) async {
      final notifier = _MockPrefsNotifier(const AppPrefs());
      await tester.pumpWidget(
        ProviderScope(
          overrides: [appPrefsProvider.overrideWith(() => notifier)],
          child: MaterialApp.router(
            routerConfig: GoRouter(
              initialLocation: '/',
              routes: [
                GoRoute(
                    path: '/',
                    builder: (_, __) => const LanguageSelectionScreen()),
                GoRoute(
                    path: '/dashboard',
                    builder: (_, __) =>
                        const Scaffold(body: Text('Dashboard'))),
                GoRoute(
                    path: '/onboarding',
                    builder: (_, __) =>
                        const Scaffold(body: Text('Onboarding'))),
              ],
            ),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.byType(FigmaGradientButton));
      await tester.pumpAndSettle();

      expect(notifier.setLanguageCalledWith, AppLanguage.en);
    });

    testWidgets('tapping continue updates provider language to Turkish',
        (tester) async {
      final notifier = _MockPrefsNotifier(const AppPrefs());
      await tester.pumpWidget(
        ProviderScope(
          overrides: [appPrefsProvider.overrideWith(() => notifier)],
          child: MaterialApp.router(
            routerConfig: GoRouter(
              initialLocation: '/',
              routes: [
                GoRoute(
                    path: '/',
                    builder: (_, __) => const LanguageSelectionScreen()),
                GoRoute(
                    path: '/dashboard',
                    builder: (_, __) =>
                        const Scaffold(body: Text('Dashboard'))),
                GoRoute(
                    path: '/onboarding',
                    builder: (_, __) =>
                        const Scaffold(body: Text('Onboarding'))),
              ],
            ),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.text('Türkçe'));
      await tester.pump();
      await tester.tap(find.byType(FigmaGradientButton));
      await tester.pumpAndSettle();

      expect(notifier.setLanguageCalledWith, AppLanguage.tr);
    });
  });
}
