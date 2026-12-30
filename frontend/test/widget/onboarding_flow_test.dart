import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:sensonova_mobile/core/l10n/app_localizations.dart';
import 'package:sensonova_mobile/presentation/screens/onboarding/onboarding_flow_screen.dart';
import 'package:sensonova_mobile/presentation/providers/app_prefs_provider.dart';

class _MockPrefsNotifier extends AppPrefsNotifier {
  _MockPrefsNotifier(this._initial);
  final AppPrefs _initial;
  bool onboardingMarkedComplete = false;

  @override
  Future<AppPrefs> build() async => _initial;

  @override
  Future<void> setLanguage(AppLanguage lang) async {}

  @override
  Future<void> completeOnboarding() async {
    onboardingMarkedComplete = true;
    state = AsyncData(AppPrefs(
      language: state.value?.language,
      onboardingCompleted: true,
    ));
  }
}

Widget _buildApp({AppPrefs? prefs, _MockPrefsNotifier? notifier}) {
  final mockPrefs = prefs ?? const AppPrefs(language: AppLanguage.en);
  final n = notifier ?? _MockPrefsNotifier(mockPrefs);
  // Locale follows the prefs language selection.
  final locale = mockPrefs.language == AppLanguage.tr
      ? const Locale('tr')
      : const Locale('en');
  return MediaQuery(
    data: const MediaQueryData(disableAnimations: true),
    child: ProviderScope(
      overrides: [
        appPrefsProvider.overrideWith(() => n),
        // Reset page counter for each test.
        onboardingPageProvider.overrideWith((ref) => 0),
      ],
      child: MaterialApp.router(
        routerConfig: GoRouter(
          initialLocation: '/',
          routes: [
            GoRoute(
                path: '/',
                builder: (_, __) => const OnboardingFlowScreen()),
            GoRoute(
                path: '/dashboard',
                builder: (_, __) =>
                    const Scaffold(body: Text('Dashboard'))),
            GoRoute(
                path: '/onboarding',
                builder: (_, __) => const OnboardingFlowScreen()),
          ],
        ),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
}

void main() {
  group('OnboardingFlowScreen — A3', () {
    testWidgets('renders first page content (English)', (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pump();

      expect(find.text('Welcome to Sensory Wristband'), findsOneWidget);
      expect(
          find.text(
              'Your personal sensory regulation companion, designed with care by occupational therapy experts.'),
          findsOneWidget);
    });

    testWidgets('renders first page content (Turkish)', (tester) async {
      await tester.pumpWidget(
          _buildApp(prefs: const AppPrefs(language: AppLanguage.tr)));
      await tester.pump();

      expect(find.text("Duyusal Bilekliğe Hoş Geldiniz"), findsOneWidget);
      expect(
          find.text(
              'Ergoterapi uzmanlarının özenle tasarladığı kişisel duyusal düzenleme arkadaşınız.'),
          findsOneWidget);
    });

    testWidgets('Skip button is visible on first page', (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pump();

      expect(find.text('Skip'), findsOneWidget);
    });

    testWidgets('shows 4 dot indicators', (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pump();

      // Each dot is an AnimatedContainer inside a Semantics widget.
      expect(find.byType(AnimatedContainer), findsNWidgets(4));
    });

    testWidgets('first page shows Continue button, last page shows Get Started',
        (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pump();

      expect(find.text('Continue'), findsOneWidget);

      // Advance to last page via Continue taps.
      for (int i = 0; i < 3; i++) {
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();
      }

      expect(find.text('Get Started'), findsOneWidget);
    });

    testWidgets('tapping Continue advances to page 2', (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pump();

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(find.text('Continuous Monitoring'), findsOneWidget);
    });

    testWidgets('all 4 pages accessible via Continue taps', (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pump();

      expect(find.text('Welcome to Sensory Wristband'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Continuous Monitoring'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Smart Detection'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Personalized Support'), findsOneWidget);
    });

    testWidgets('tapping Get Started marks onboarding complete', (tester) async {
      final notifier =
          _MockPrefsNotifier(const AppPrefs(language: AppLanguage.en));
      await tester.pumpWidget(_buildApp(notifier: notifier));
      await tester.pump();

      // Advance to last page.
      for (int i = 0; i < 3; i++) {
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();
      }

      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      expect(notifier.onboardingMarkedComplete, isTrue);
    });

    testWidgets('tapping Skip marks onboarding complete immediately',
        (tester) async {
      final notifier =
          _MockPrefsNotifier(const AppPrefs(language: AppLanguage.en));
      await tester.pumpWidget(_buildApp(notifier: notifier));
      await tester.pump();

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(notifier.onboardingMarkedComplete, isTrue);
    });

    testWidgets('Turkish labels shown when language is tr', (tester) async {
      await tester.pumpWidget(
          _buildApp(prefs: const AppPrefs(language: AppLanguage.tr)));
      await tester.pump();

      expect(find.text('Geç'), findsOneWidget); // Skip in Turkish
      expect(find.text('Devam'), findsOneWidget); // Continue in Turkish
    });

    testWidgets('dot Semantics labels follow page count', (tester) async {
      await tester.pumpWidget(_buildApp());
      await tester.pump();

      // Each dot has a Semantics label like "Page N of 4" (EN locale).
      expect(find.bySemanticsLabel('Page 1 of 4'), findsOneWidget);
      expect(find.bySemanticsLabel('Page 2 of 4'), findsOneWidget);
      expect(find.bySemanticsLabel('Page 3 of 4'), findsOneWidget);
      expect(find.bySemanticsLabel('Page 4 of 4'), findsOneWidget);
    });
  });
}
