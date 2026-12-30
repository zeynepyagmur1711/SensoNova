import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:sensonova_mobile/core/l10n/app_localizations.dart';
import 'package:sensonova_mobile/data/auth/fake_auth_repository.dart';
import 'package:sensonova_mobile/domain/repositories/i_auth_repository.dart';
import 'package:sensonova_mobile/presentation/providers/auth_provider.dart';
import 'package:sensonova_mobile/presentation/screens/onboarding/auth_screen.dart';
import 'package:sensonova_mobile/presentation/widgets/figma/figma_gradient_button.dart';

import '../mocks/in_memory_token_storage.dart';

GoRouter _testRouter({required Widget home}) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (_, __) => home),
      GoRoute(
          path: '/profile-setup',
          builder: (_, __) => const Scaffold(body: Text('Profile'))),
      GoRoute(
          path: '/dashboard',
          builder: (_, __) => const Scaffold(body: Text('Dashboard'))),
    ],
  );
}

Widget _buildApp({required IAuthRepository repository}) {
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(repository),
    ],
    child: MaterialApp.router(
      routerConfig: _testRouter(home: const AuthScreen()),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

void main() {
  group('AuthScreen', () {
    late InMemoryTokenStorage storage;
    late FakeAuthRepository repo;

    setUp(() {
      storage = InMemoryTokenStorage();
      repo = FakeAuthRepository(storage: storage);
    });

    testWidgets('renders sign-in content by default', (tester) async {
      await tester.pumpWidget(_buildApp(repository: repo));
      await tester.pump();

      expect(find.text('Sign In'), findsWidgets);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('or continue with'), findsOneWidget);
    });

    testWidgets('shows error on empty submit', (tester) async {
      await tester.pumpWidget(_buildApp(repository: repo));
      await tester.pump();

      await tester.ensureVisible(find.byType(FigmaGradientButton));
      await tester.tap(find.byType(FigmaGradientButton));
      await tester.pump();

      expect(find.text('This field is required'), findsWidgets);
    });

    testWidgets('validates email format', (tester) async {
      await tester.pumpWidget(_buildApp(repository: repo));
      await tester.pump();

      await tester.enterText(find.byType(TextFormField).first, 'not-email');
      await tester.ensureVisible(find.byType(FigmaGradientButton));
      await tester.tap(find.byType(FigmaGradientButton));
      await tester.pump();

      expect(find.text('Please enter a valid email'), findsOneWidget);
    });

    testWidgets('switches to sign-up mode and shows role selector',
        (tester) async {
      await tester.pumpWidget(_buildApp(repository: repo));
      await tester.pump();

      await tester.ensureVisible(find.text('Sign Up'));
      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();

      expect(find.text('I am a'), findsOneWidget);
      expect(find.text('Account Type'), findsNothing);
      expect(find.text('Create your account'), findsOneWidget);
    });

    testWidgets('successful login navigates to profile setup when empty name',
        (tester) async {
      await tester.pumpWidget(_buildApp(repository: repo));
      await tester.pump();

      await tester.enterText(
          find.byType(TextFormField).at(0), 'test@patient.com');
      await tester.enterText(find.byType(TextFormField).at(1), 'Test123!');
      await tester.ensureVisible(find.byType(FigmaGradientButton));
      await tester.tap(find.byType(FigmaGradientButton));
      await tester.pumpAndSettle();

      expect(find.text('Profile'), findsOneWidget);
    });

    testWidgets('failed login shows error banner', (tester) async {
      await tester.pumpWidget(_buildApp(repository: repo));
      await tester.pump();

      await tester.enterText(
          find.byType(TextFormField).at(0), 'test@patient.com');
      await tester.enterText(find.byType(TextFormField).at(1), 'wrong');
      await tester.ensureVisible(find.byType(FigmaGradientButton));
      await tester.tap(find.byType(FigmaGradientButton));
      await tester.pumpAndSettle();

      expect(find.text('Invalid email or password'), findsOneWidget);
    });

    testWidgets('successful registration navigates to profile setup',
        (tester) async {
      await tester.pumpWidget(_buildApp(repository: repo));
      await tester.pump();

      await tester.ensureVisible(find.text('Sign Up'));
      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'new@test.com');
      await tester.enterText(fields.at(1), 'Test123!');
      await tester.ensureVisible(find.byType(FigmaGradientButton));
      await tester.tap(find.byType(FigmaGradientButton));
      await tester.pumpAndSettle();

      expect(find.text('Profile'), findsOneWidget);
    });
  });
}
