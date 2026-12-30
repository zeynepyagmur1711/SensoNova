import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:sensonova_mobile/core/l10n/app_localizations.dart';
import 'package:sensonova_mobile/data/auth/fake_auth_repository.dart';
import 'package:sensonova_mobile/domain/repositories/i_auth_repository.dart';
import 'package:sensonova_mobile/presentation/providers/app_prefs_provider.dart';
import 'package:sensonova_mobile/presentation/providers/auth_provider.dart';
import 'package:sensonova_mobile/presentation/screens/onboarding/profile_setup_screen.dart';
import 'package:sensonova_mobile/presentation/widgets/figma/figma_gradient_button.dart';

import '../mocks/in_memory_token_storage.dart';

GoRouter _testRouter({required Widget home}) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (_, __) => home),
      GoRoute(
          path: '/dashboard',
          builder: (_, __) => const Scaffold(body: Text('Dashboard'))),
    ],
  );
}

class _MockPrefsNotifier extends AppPrefsNotifier {
  _MockPrefsNotifier(this._initial);
  final AppPrefs _initial;
  bool profileMarkedComplete = false;

  @override
  Future<AppPrefs> build() async => _initial;

  @override
  Future<void> setLanguage(AppLanguage lang) async {}

  @override
  Future<void> completeOnboarding() async {}

  @override
  Future<void> completeProfileSetup() async {
    profileMarkedComplete = true;
    final cur = state.valueOrNull ?? const AppPrefs();
    state = AsyncData(AppPrefs(
      language: cur.language,
      onboardingCompleted: cur.onboardingCompleted,
      profileCompleted: true,
    ));
  }
}

Widget _buildApp({
  required IAuthRepository repository,
  _MockPrefsNotifier? prefsNotifier,
}) {
  final notifier =
      prefsNotifier ?? _MockPrefsNotifier(const AppPrefs(language: AppLanguage.en));
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(repository),
      appPrefsProvider.overrideWith(() => notifier),
    ],
    child: MaterialApp.router(
      routerConfig: _testRouter(home: const ProfileSetupScreen()),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

void main() {
  group('ProfileSetupScreen', () {
    late InMemoryTokenStorage storage;
    late FakeAuthRepository repo;

    setUp(() async {
      storage = InMemoryTokenStorage();
      repo = FakeAuthRepository(storage: storage);
      await repo.login('test@patient.com', 'Test123!');
    });

    testWidgets('renders profile setup form', (tester) async {
      await tester.pumpWidget(_buildApp(repository: repo));
      await tester.pump();

      expect(find.text('Set Up Your Profile'), findsOneWidget);
      expect(find.text('Name'), findsOneWidget);
      expect(find.text('Age Group'), findsOneWidget);
      expect(find.text('Primary Goal'), findsOneWidget);
    });

    testWidgets('shows required validation error on empty submit',
        (tester) async {
      await tester.pumpWidget(_buildApp(repository: repo));
      await tester.pump();

      await tester.ensureVisible(find.byType(FigmaGradientButton));
      await tester.tap(find.byType(FigmaGradientButton));
      await tester.pump();

      expect(find.text('This field is required'), findsOneWidget);
    });

    testWidgets('completing form navigates to dashboard', (tester) async {
      final prefsNotifier =
          _MockPrefsNotifier(const AppPrefs(language: AppLanguage.en));
      await tester.pumpWidget(
          _buildApp(repository: repo, prefsNotifier: prefsNotifier));
      await tester.pump();

      await tester.enterText(find.byType(TextFormField).first, 'John Doe');
      await tester.ensureVisible(find.byType(FigmaGradientButton));
      await tester.tap(find.byType(FigmaGradientButton));
      await tester.pumpAndSettle();

      expect(find.text('Dashboard'), findsOneWidget);
      expect(prefsNotifier.profileMarkedComplete, isTrue);

      final user = await repo.getCurrentUser();
      expect(user?.fullName, 'John Doe');
    });

    testWidgets('can select age group and goal after scrolling',
        (tester) async {
      await tester.pumpWidget(_buildApp(repository: repo));
      await tester.pump();

      await tester.ensureVisible(find.text('Adult (18-64)'));
      await tester.tap(find.text('Adult (18-64)'));
      await tester.pump();

      await tester.ensureVisible(find.text('Focus and attention'));
      await tester.tap(find.text('Focus and attention'));
      await tester.pump();

      await tester.enterText(find.byType(TextFormField).first, 'Jane Doe');
      await tester.ensureVisible(find.byType(FigmaGradientButton));
      await tester.tap(find.byType(FigmaGradientButton));
      await tester.pumpAndSettle();

      final user = await repo.getCurrentUser();
      expect(user?.fullName, 'Jane Doe');
      expect(user?.ageGroup, 'Adult (18-64)');
      expect(user?.usageGoal, 'Focus and attention');
    });

    testWidgets('can select sensory preferences after scrolling',
        (tester) async {
      await tester.pumpWidget(_buildApp(repository: repo));
      await tester.pump();

      await tester.ensureVisible(find.text('Deep Pressure'));
      await tester.tap(find.text('Deep Pressure'));
      await tester.pump();

      await tester.ensureVisible(find.text('Vibration'));
      await tester.tap(find.text('Vibration'));
      await tester.pump();

      await tester.enterText(find.byType(TextFormField).first, 'Alex Doe');
      await tester.ensureVisible(find.byType(FigmaGradientButton));
      await tester.tap(find.byType(FigmaGradientButton));
      await tester.pumpAndSettle();

      final user = await repo.getCurrentUser();
      expect(user?.sensoryPreferences, contains('deep-pressure'));
      expect(user?.sensoryPreferences, contains('vibration'));
    });
  });
}
