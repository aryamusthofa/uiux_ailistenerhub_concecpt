import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_theme_mode.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/device_utils.dart';
import '../../domain/entities/mood_entry.dart';

/// Provider for SharedPreferences instance.
/// 
/// This is overridden in main.dart with the actual instance.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences not initialized');
});

/// Provider for the theme state.
/// 
/// Use this to watch theme changes and get current theme data.
final themeProvider = StateNotifierProvider<ThemeNotifier, AppThemeState>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return ThemeNotifier(prefs);
});

/// Provider to get the current ThemeData.
/// 
/// This is a computed provider that derives ThemeData from theme state.
final themeDataProvider = Provider<ThemeData>((ref) {
  final themeState = ref.watch(themeProvider);
  return AppTheme.getThemeData(themeState.mode);
});

/// Provider to check if current theme is dark.
final isDarkModeProvider = Provider<bool>((ref) {
  final themeState = ref.watch(themeProvider);
  if (themeState.mode == AppThemeMode.system) {
    // In a real app, you'd check platform brightness here
    return false;
  }
  return themeState.mode == AppThemeMode.dark ||
         themeState.mode == AppThemeMode.midnightEmotion ||
         themeState.mode == AppThemeMode.premiumGrey ||
         themeState.mode == AppThemeMode.ocean;
});

/// State class for theme management.
/// 
/// Contains all theme-related state that should persist across sessions.
class AppThemeState {
  final AppThemeMode mode;
  final Color? activeGradientColor;
  final double blurStrength;
  final bool isLowPowerMode;
  final MoodType? currentMood;

  const AppThemeState({
    this.mode = AppThemeMode.light,
    this.activeGradientColor,
    this.blurStrength = 10.0,
    this.isLowPowerMode = false,
    this.currentMood,
  });

  AppThemeState copyWith({
    AppThemeMode? mode,
    Color? activeGradientColor,
    double? blurStrength,
    bool? isLowPowerMode,
    MoodType? currentMood,
    bool clearMood = false,
  }) {
    return AppThemeState(
      mode: mode ?? this.mode,
      activeGradientColor: activeGradientColor ?? this.activeGradientColor,
      blurStrength: blurStrength ?? this.blurStrength,
      isLowPowerMode: isLowPowerMode ?? this.isLowPowerMode,
      currentMood: clearMood ? null : (currentMood ?? this.currentMood),
    );
  }

  @override
  String toString() {
    return 'AppThemeState(mode: $mode, blurStrength: $blurStrength, '
        'isLowPowerMode: $isLowPowerMode, currentMood: $currentMood)';
  }
}

/// Theme notifier that manages theme state.
/// 
/// Handles:
/// - Theme mode switching (light/dark/premium)
/// - Mood-based gradient color transitions
/// - Low power mode detection
/// - Persistence to SharedPreferences
class ThemeNotifier extends StateNotifier<AppThemeState> {
  final SharedPreferences _prefs;
  
  // Storage keys
  static const String _themeModeKey = 'app_theme_mode';
  static const String _blurStrengthKey = 'app_blur_strength';
  static const String _lowPowerModeKey = 'app_low_power_mode';

  ThemeNotifier(this._prefs) : super(const AppThemeState()) {
    _loadSavedState();
    _checkDevicePerformance();
  }

  /// Load saved theme state from SharedPreferences.
  void _loadSavedState() {
    final savedMode = _prefs.getString(_themeModeKey);
    final savedBlurStrength = _prefs.getDouble(_blurStrengthKey);
    final savedLowPowerMode = _prefs.getBool(_lowPowerModeKey);

    AppThemeMode mode = AppThemeMode.light;
    if (savedMode != null) {
      mode = AppThemeMode.values.firstWhere(
        (e) => e.name == savedMode,
        orElse: () => AppThemeMode.light,
      );
    }

    state = state.copyWith(
      mode: mode,
      blurStrength: savedBlurStrength ?? 10.0,
      isLowPowerMode: savedLowPowerMode ?? false,
    );
  }

  /// Check device performance and adjust settings if needed.
  Future<void> _checkDevicePerformance() async {
    final isLowPerformance = await DeviceUtils.isLowPerformanceDevice();
    if (isLowPerformance && !state.isLowPowerMode) {
      // Auto-enable low power mode on low-end devices
      await setLowPowerMode(true);
    }
  }

  /// Set the theme mode.
  /// 
  /// Premium themes may require user to have premium status.
  Future<void> setThemeMode(AppThemeMode mode, {bool isPremium = false}) async {
    // Check if trying to set a premium theme without premium status
    if (mode.isPremium && !isPremium) {
      // Could throw an exception or silently fall back
      // For now, we'll allow it but this is where premium check would go
    }

    await _prefs.setString(_themeModeKey, mode.name);
    state = state.copyWith(mode: mode);
  }

  /// Set the mood vibe which triggers gradient color transition.
  /// 
  /// This smoothly transitions the aurora background color based on mood.
  void setVibe(MoodType mood) {
    state = state.copyWith(
      activeGradientColor: mood.primaryColor,
      currentMood: mood,
    );
  }

  /// Clear the current mood vibe.
  void clearVibe() {
    state = state.copyWith(
      activeGradientColor: null,
      clearMood: true,
    );
  }

  /// Set the blur strength for glass effects.
  /// 
  /// [strength] should be between 0.0 and 20.0
  Future<void> setBlurStrength(double strength) async {
    final clampedStrength = strength.clamp(0.0, 20.0);
    await _prefs.setDouble(_blurStrengthKey, clampedStrength);
    state = state.copyWith(blurStrength: clampedStrength);
  }

  /// Toggle low power mode.
  /// 
  /// When enabled, animations are reduced and effects are simplified.
  Future<void> toggleLowPowerMode() async {
    await setLowPowerMode(!state.isLowPowerMode);
  }

  /// Set low power mode explicitly.
  Future<void> setLowPowerMode(bool enabled) async {
    await _prefs.setBool(_lowPowerModeKey, enabled);
    state = state.copyWith(isLowPowerMode: enabled);
  }

  /// Get the current ThemeData.
  ThemeData get currentThemeData => AppTheme.getThemeData(state.mode);

  /// Check if the current theme is a dark theme.
  bool get isDarkTheme {
    switch (state.mode) {
      case AppThemeMode.dark:
      case AppThemeMode.midnightEmotion:
      case AppThemeMode.premiumGrey:
      case AppThemeMode.ocean:
        return true;
      default:
        return false;
    }
  }

  /// Get the appropriate animation duration based on power mode.
  Duration get animationDuration {
    if (state.isLowPowerMode) {
      return const Duration(milliseconds: 150);
    }
    return const Duration(milliseconds: 300);
  }

  /// Get the aurora animation duration (longer for calming effect).
  Duration get auroraAnimationDuration {
    if (state.isLowPowerMode) {
      return const Duration(milliseconds: 500);
    }
    return const Duration(milliseconds: 800);
  }
}

/// Provider to get the current mood color.
/// 
/// Returns null if no mood is selected.
final moodColorProvider = Provider<Color?>((ref) {
  final themeState = ref.watch(themeProvider);
  return themeState.currentMood?.primaryColor;
});

/// Provider to check if low power mode is enabled.
final lowPowerModeProvider = Provider<bool>((ref) {
  final themeState = ref.watch(themeProvider);
  return themeState.isLowPowerMode;
});

/// Provider to get the current blur strength.
final blurStrengthProvider = Provider<double>((ref) {
  final themeState = ref.watch(themeProvider);
  return themeState.blurStrength;
});
