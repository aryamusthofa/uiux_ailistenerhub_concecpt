/// Theme mode constants for the app.
/// 
/// This file is in core/ to avoid circular imports between
/// presentation/providers and core/theme.
/// 
/// Reference: AUDIT_REPORT_COMPREHENSIVE.md - AppThemeMode undefined fix
enum AppThemeMode {
  /// Light theme mode
  light,
  
  /// Dark theme mode
  dark,
  
  /// System default theme mode
  system,
  
  /// Calm grey theme (premium)
  calmGrey,
  
  /// Cyberpunk theme (premium)
  cyberpunk,
  
  /// RGB theme (premium)
  rgb,
  
  /// Vintage theme (premium)
  vintage,
  
  /// Ocean theme (premium)
  ocean,
  
  /// Flower theme (premium)
  flower,
  
  /// Electro theme (premium)
  electro,
  
  /// Midnight emotion theme (premium)
  midnightEmotion,
  
  /// Premium grey theme (premium)
  premiumGrey,
  
  /// Ocean Premium theme (premium - enhanced)
  oceanPremium,
  
  /// Aurora Luxe theme (premium - enhanced)
  auroraLuxe,
}

/// Extension for AppThemeMode to get display properties.
extension AppThemeModeExtension on AppThemeMode {
  /// Get the display name for this theme mode.
  String get displayName {
    switch (this) {
      case AppThemeMode.light:
        return 'Calm Light';
      case AppThemeMode.dark:
        return 'Deep Dark';
      case AppThemeMode.system:
        return 'System';
      case AppThemeMode.calmGrey:
        return 'Calm Grey';
      case AppThemeMode.cyberpunk:
        return 'Cyberpunk';
      case AppThemeMode.rgb:
        return 'RGB';
      case AppThemeMode.vintage:
        return 'Vintage';
      case AppThemeMode.ocean:
        return 'Ocean';
      case AppThemeMode.flower:
        return 'Flower';
      case AppThemeMode.electro:
        return 'Electro';
      case AppThemeMode.midnightEmotion:
        return 'Midnight Emotion';
      case AppThemeMode.premiumGrey:
        return 'Premium Grey';
      case AppThemeMode.oceanPremium:
        return 'Ocean Premium';
      case AppThemeMode.auroraLuxe:
        return 'Aurora Luxe';
    }
  }

  /// Check if this is a premium theme.
  bool get isPremium {
    switch (this) {
      case AppThemeMode.light:
      case AppThemeMode.dark:
      case AppThemeMode.system:
        return false;
      default:
        return true;
    }
  }

  /// Get the storage key for this theme mode.
  String get storageKey => name;
}
