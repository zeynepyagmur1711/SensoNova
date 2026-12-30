import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:sensonova_mobile/core/l10n/app_localizations.dart';
import 'package:sensonova_mobile/presentation/screens/onboarding/splash_screen.dart';
import 'package:sensonova_mobile/presentation/providers/app_prefs_provider.dart';

class _MockPrefsNotifier extends AppPrefsNotifier {
  _MockPrefsNotifier(this._initial);
  final AppPrefs _initial;

  @override
  Future<AppPrefs> build() async => _initial;

  @override
  Future<void> setLanguage(AppLanguage lang) async {}

  @override
  Future<void> completeOnboarding() async {}
}

/// Auth guard matching app_router.dart logic, used in routing tests below.
String? _guard(AppPrefs? prefs, GoRouterState state) {
  final loc = state.matchedLocation;
  if (loc == '/splash') return null;
  if (prefs == null) return null;
  if (prefs.language == null) {
    return loc == '/language-select' ? null : '/language-select';
  }
  if (!prefs.onboardingCompleted) {
    return loc == '/onboarding' ? null : '/onboarding';
  }
  return null;
}

Widget _buildApp({
  AppPrefs? prefs,
  bool disableAnimations = false,
  bool withGuard = false,
}) {
  final mockPrefs = prefs ?? const AppPrefs();
  final notifier = _MockPrefsNotifier(mockPrefs);

  final router = GoRouter(
    initialLocation: '/splash',
    redirect: withGuard ? (_, state) => _guard(mockPrefs, state) : null,
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(
          path: '/dashboard',
          builder: (_, __) => const Scaffold(body: Text('Dashboard'))),
      GoRoute(
          path: '/language-select',
          builder: (_, __) =>
              const Scaffold(body: Text('Language Select'))),
      GoRoute(
          path: '/onboarding',
          builder: (_, __) => const Scaffold(body: Text('Onboarding'))),
    ],
  );

  return MediaQuery(
    data: MediaQueryData(disableAnimations: disableAnimations),
    child: ProviderScope(
      overrides: [
        appPrefsProvider.overrideWith(() => notifier),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
}

void main() {
  group('SplashScreen — A2', () {
    testWidgets('renders app name and tagline', (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pump();

      expect(find.text('Duyusal Bileklik'), findsOneWidget);
      expect(find.textContaining('Klinik inovasyonla desteklenen'), findsOneWidget);

      // Drain the pending 3-second timer so the test exits cleanly.
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    });

    testWidgets('renders wave icon and orbiting badges', (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pump();

      expect(find.byIcon(Icons.waves), findsOneWidget);
      expect(find.byIcon(Icons.monitor_heart_outlined), findsOneWidget);
      expect(find.byIcon(Icons.favorite_border), findsOneWidget);

      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    });

    testWidgets('has light gradient background', (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pump();

      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(SplashScreen),
          matching: find.byType(Container).first,
        ),
      );
      expect(container.decoration, isA<BoxDecoration>());
      final decoration = container.decoration as BoxDecoration;
      expect(decoration.gradient, isA<LinearGradient>());

      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    });

    testWidgets('has Semantics label for screen readers', (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pump();

      final semanticsWidgets =
          tester.widgetList<Semantics>(find.byType(Semantics));
      final hasLabel = semanticsWidgets.any((s) =>
          s.properties.label ==
          'Duyusal Bileklik — Duyusal Regülasyon Uygulaması');
      expect(hasLabel, isTrue);

      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    });

    testWidgets('navigates away from splash after 3 seconds', (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pump();

      expect(find.text('Duyusal Bileklik'), findsOneWidget);

      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      // Splash navigates to /dashboard; it is no longer visible.
      expect(find.text('Duyusal Bileklik'), findsNothing);
      expect(find.text('Dashboard'), findsOneWidget);
    });

    testWidgets('navigates immediately when disableAnimations is true',
        (tester) async {
      await tester.pumpWidget(
          _buildApp(prefs: const AppPrefs(), disableAnimations: true));
      // Zero delay — timer fires synchronously before first pump returns.
      await tester.pump();
      await tester.pumpAndSettle();

      // Splash navigated away.
      expect(find.text('Duyusal Bileklik'), findsNothing);
    });

    // Guard-aware routing tests (use withGuard: true to apply redirect logic).

    testWidgets('guard redirects to language-select when no language set',
        (tester) async {
      await tester.pumpWidget(
          _buildApp(prefs: const AppPrefs(), withGuard: true));
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      expect(find.text('Language Select'), findsOneWidget);
    });

    testWidgets('guard redirects to onboarding when language set but not done',
        (tester) async {
      await tester.pumpWidget(_buildApp(
        prefs: const AppPrefs(language: AppLanguage.en),
        withGuard: true,
      ));
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      expect(find.text('Onboarding'), findsOneWidget);
    });

    testWidgets('guard allows dashboard when setup complete', (tester) async {
      await tester.pumpWidget(_buildApp(
        prefs: const AppPrefs(
            language: AppLanguage.en, onboardingCompleted: true),
        withGuard: true,
      ));
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      expect(find.text('Dashboard'), findsOneWidget);
    });
  });
}
