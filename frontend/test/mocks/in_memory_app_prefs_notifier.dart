import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sensonova_mobile/presentation/providers/app_prefs_provider.dart';

/// In-memory [AppPrefsNotifier] that avoids secure storage in widget tests.
class InMemoryAppPrefsNotifier extends AppPrefsNotifier {
  AppPrefs _prefs = const AppPrefs();

  @override
  Future<AppPrefs> build() async => _prefs;

  @override
  Future<void> setLanguage(AppLanguage lang) async {
    _prefs = AppPrefs(
      language: lang,
      onboardingCompleted: _prefs.onboardingCompleted,
      profileCompleted: _prefs.profileCompleted,
      themeMode: _prefs.themeMode,
    );
    state = AsyncData(_prefs);
  }

  @override
  Future<void> setThemeMode(ThemeMode mode) async {
    _prefs = AppPrefs(
      language: _prefs.language,
      onboardingCompleted: _prefs.onboardingCompleted,
      profileCompleted: _prefs.profileCompleted,
      themeMode: mode,
    );
    state = AsyncData(_prefs);
  }

  @override
  Future<void> completeOnboarding() async {
    _prefs = AppPrefs(
      language: _prefs.language,
      onboardingCompleted: true,
      profileCompleted: _prefs.profileCompleted,
      themeMode: _prefs.themeMode,
    );
    state = AsyncData(_prefs);
  }

  @override
  Future<void> completeProfileSetup() async {
    _prefs = AppPrefs(
      language: _prefs.language,
      onboardingCompleted: _prefs.onboardingCompleted,
      profileCompleted: true,
      themeMode: _prefs.themeMode,
    );
    state = AsyncData(_prefs);
  }

  @override
  Future<void> clearAll() async {
    _prefs = const AppPrefs();
    state = AsyncData(_prefs);
  }
}
