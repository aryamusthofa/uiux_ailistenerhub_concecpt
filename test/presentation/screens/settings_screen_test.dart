import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ai_curhat_app/presentation/screens/settings/settings_screen.dart';
import 'package:ai_curhat_app/presentation/providers/theme_provider.dart';

/// Widget tests for SettingsScreen.
/// 
/// Tests verify:
/// - Settings screen renders correctly
/// - Theme selector is present
/// - Low power mode toggle works
/// - Blur strength slider is present
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  group('SettingsScreen', () {
    testWidgets('renders with all sections', (tester) async {
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const MaterialApp(
            home: SettingsScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify title
      expect(find.text('Settings'), findsOneWidget);

      // Verify sections
      expect(find.text('APPEARANCE'), findsOneWidget);
      expect(find.text('PERFORMANCE'), findsOneWidget);
      expect(find.text('ACCESSIBILITY'), findsOneWidget);
      expect(find.text('ABOUT'), findsOneWidget);

      // Verify theme selector
      expect(find.text('Select Theme'), findsOneWidget);

      // Verify performance options
      expect(find.text('Low Power Mode'), findsOneWidget);
      expect(find.text('Glass Effect Intensity'), findsOneWidget);
    });

    testWidgets('theme options are displayed', (tester) async {
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const MaterialApp(
            home: SettingsScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify theme options
      expect(find.text('Calm Light'), findsOneWidget);
      expect(find.text('Deep Dark'), findsOneWidget);
      expect(find.text('Midnight Emotion'), findsOneWidget);
      expect(find.text('Premium Grey'), findsOneWidget);
      expect(find.text('Ocean'), findsOneWidget);
    });

    testWidgets('low power mode toggle can be tapped', (tester) async {
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const MaterialApp(
            home: SettingsScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Find and tap the low power mode toggle
      final toggle = find.byType(SwitchListTile);
      expect(toggle, findsOneWidget);

      // Tap the toggle
      await tester.tap(toggle);
      await tester.pump();

      // Verify toggle state changed
      final switchWidget = tester.widget<SwitchListTile>(toggle);
      expect(switchWidget.value, isTrue);
    });

    testWidgets('blur strength slider is present', (tester) async {
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const MaterialApp(
            home: SettingsScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify slider is present
      expect(find.byType(Slider), findsOneWidget);
    });

    testWidgets('accessibility options are present', (tester) async {
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const MaterialApp(
            home: SettingsScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify accessibility options
      expect(find.text('Large Text'), findsOneWidget);
      expect(find.text('High Contrast'), findsOneWidget);
    });

    testWidgets('about section is present', (tester) async {
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const MaterialApp(
            home: SettingsScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify about section
      expect(find.text('About AI Listener Hub'), findsOneWidget);
      expect(find.text('Version 1.0.0'), findsOneWidget);
      expect(find.text('Privacy Policy'), findsOneWidget);
      expect(find.text('Help & Support'), findsOneWidget);
    });
  });
}
