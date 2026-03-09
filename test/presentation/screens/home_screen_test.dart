import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ai_curhat_app/presentation/screens/home/home_screen.dart';
import 'package:ai_curhat_app/presentation/providers/theme_provider.dart';

/// Widget tests for HomeScreen.
/// 
/// Tests verify:
/// - Home screen renders correctly
/// - Mood selector is present
/// - Start chat button works
/// - Greeting is displayed
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  group('HomeScreen', () {
    testWidgets('renders with greeting and mood selector', (tester) async {
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify app title
      expect(find.text('AI Listener Hub'), findsOneWidget);

      // Verify greeting is present (one of the time-based greetings)
      final greetingFinder = find.byWidgetPredicate((widget) {
        if (widget is Text) {
          final text = widget.data ?? '';
          return text.startsWith('Good');
        }
        return false;
      });
      expect(greetingFinder, findsOneWidget);

      // Verify mood selector prompt
      expect(find.text('How are you feeling?'), findsOneWidget);

      // Verify start chat button
      expect(find.text('Start Chatting'), findsOneWidget);
      expect(find.byIcon(Icons.chat_bubble_outline), findsOneWidget);
    });

    testWidgets('mood selector shows all mood options', (tester) async {
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify mood selector is present
      expect(find.text('Select your mood'), findsOneWidget);

      // Verify mood chips
      expect(find.text('Calm'), findsOneWidget);
      expect(find.text('Happy'), findsOneWidget);
      expect(find.text('Sad'), findsOneWidget);
      expect(find.text('Anxious'), findsOneWidget);
    });

    testWidgets('settings button is present', (tester) async {
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const MaterialApp(
            home: HomeScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify settings button
      expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
    });
  });
}
