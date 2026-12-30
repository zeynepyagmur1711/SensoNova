import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

enum AppLanguage { en, tr }

class AppPrefs {
  final AppLanguage? language;
  final bool onboardingCompleted;
  final bool profileCompleted;
  final bool baselineCompleted;
  final ThemeMode themeMode;

  const AppPrefs({
    this.language,
    this.onboardingCompleted = false,
    this.profileCompleted = false,
    this.baselineCompleted = false,
    this.themeMode = ThemeMode.system,
  });
}

class AppPrefsNotifier extends AsyncNotifier<AppPrefs> {
  static const _storage = FlutterSecureStorage();
  static const _keyLanguage = 'preferred_language';
  static const _keyOnboarding = 'onboarding_completed';
  static const _keyProfile = 'profile_completed';
  static const _keyBaseline = 'baseline_completed';
  static const _keyTheme = 'theme_mode';

  @override
  Future<AppPrefs> build() async {
    final lang = await _storage.read(key: _keyLanguage);
    final done = await _storage.read(key: _keyOnboarding);
    final profileDone = await _storage.read(key: _keyProfile);
    final baselineDone = await _storage.read(key: _keyBaseline);
    final theme = await _storage.read(key: _keyTheme);
    return AppPrefs(
      language: lang == 'tr'
          ? AppLanguage.tr
          : lang == 'en'
              ? AppLanguage.en
              : null,
      onboardingCompleted: done == 'true',
      profileCompleted: profileDone == 'true',
      baselineCompleted: baselineDone == 'true',
      themeMode: _parseThemeMode(theme),
    );
  }

  ThemeMode _parseThemeMode(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setLanguage(AppLanguage lang) async {
    await _storage.write(key: _keyLanguage, value: lang.name);
    final cur = state.valueOrNull ?? const AppPrefs();
    state = AsyncData(AppPrefs(
      language: lang,
      onboardingCompleted: cur.onboardingCompleted,
      profileCompleted: cur.profileCompleted,
      themeMode: cur.themeMode,
    ));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _storage.write(key: _keyTheme, value: mode.name);
    final cur = state.valueOrNull ?? const AppPrefs();
    state = AsyncData(AppPrefs(
      language: cur.language,
      onboardingCompleted: cur.onboardingCompleted,
      profileCompleted: cur.profileCompleted,
      themeMode: mode,
    ));
  }

  Future<void> completeOnboarding() async {
    await _storage.write(key: _keyOnboarding, value: 'true');
    final cur = state.valueOrNull ?? const AppPrefs();
    state = AsyncData(AppPrefs(
      language: cur.language,
      onboardingCompleted: true,
      profileCompleted: cur.profileCompleted,
      themeMode: cur.themeMode,
    ));
  }

  Future<void> completeProfileSetup() async {
    await _storage.write(key: _keyProfile, value: 'true');
    final cur = state.valueOrNull ?? const AppPrefs();
    state = AsyncData(AppPrefs(
      language: cur.language,
      onboardingCompleted: cur.onboardingCompleted,
      profileCompleted: true,
      baselineCompleted: cur.baselineCompleted,
      themeMode: cur.themeMode,
    ));
  }

  Future<void> completeBaselineCollection() async {
    await _storage.write(key: _keyBaseline, value: 'true');
    final cur = state.valueOrNull ?? const AppPrefs();
    state = AsyncData(AppPrefs(
      language: cur.language,
      onboardingCompleted: cur.onboardingCompleted,
      profileCompleted: cur.profileCompleted,
      baselineCompleted: true,
      themeMode: cur.themeMode,
    ));
  }

  Future<void> clearAll() async {
    await _storage.deleteAll();
    state = const AsyncData(AppPrefs());
  }
}

final appPrefsProvider = AsyncNotifierProvider<AppPrefsNotifier, AppPrefs>(
  AppPrefsNotifier.new,
);
