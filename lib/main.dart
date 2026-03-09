import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/theme/app_theme.dart';
import 'presentation/navigation/app_router.dart';
import 'presentation/providers/theme_provider.dart';

/// Main entry point for AI Listener Hub app.
/// 
/// Initializes:
/// - WidgetsFlutterBinding
/// - SharedPreferences
/// - ProviderScope with overrides
/// 
/// Reference: 01_STEP_FOUNDATION_V2.md - Core Setup
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize SharedPreferences
  final prefs = await SharedPreferences.getInstance();

  // Pre-load Poppins font to prevent flash of unstyled text
  await GoogleFonts.pendingFonts([GoogleFonts.poppins()]);

  runApp(
    ProviderScope(
      overrides: [
        // Override sharedPreferencesProvider with actual instance
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const AIListenerHubApp(),
    ),
  );
}

/// Root widget of the application.
/// 
/// Features:
/// - Dynamic theming based on user preference
/// - GoRouter navigation
/// - Material 3 design
class AIListenerHubApp extends ConsumerWidget {
  const AIListenerHubApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeData = ref.watch(themeDataProvider);

    return MaterialApp.router(
      title: 'AI Listener Hub',
      debugShowCheckedModeBanner: false,
      
      // Theme configuration
      theme: AppTheme.calmLightTheme,
      darkTheme: AppTheme.deepDarkTheme,
      themeMode: _getThemeMode(ref),
      
      // Router configuration
      routerConfig: router,
      
      // Material 3 enabled
      // (already set in individual ThemeData)
    );
  }

  /// Get the appropriate ThemeMode based on provider state.
  ThemeMode _getThemeMode(WidgetRef ref) {
    final themeState = ref.watch(themeProvider);
    
    switch (themeState.mode) {
      case AppThemeMode.light:
      case AppThemeMode.calmGrey:
        return ThemeMode.light;
      case AppThemeMode.dark:
      case AppThemeMode.midnightEmotion:
      case AppThemeMode.premiumGrey:
      case AppThemeMode.ocean:
      case AppThemeMode.cyberpunk:
      case AppThemeMode.rgb:
      case AppThemeMode.vintage:
      case AppThemeMode.flower:
      case AppThemeMode.electro:
        return ThemeMode.dark;
      case AppThemeMode.system:
        return ThemeMode.system;
    }
  }
}
