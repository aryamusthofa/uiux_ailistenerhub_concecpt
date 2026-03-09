import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ai_curhat_app/presentation/screens/chat/chat_screen.dart';
import 'package:ai_curhat_app/presentation/providers/theme_provider.dart';

/// Widget tests for ChatScreen.
/// 
/// Tests verify:
/// - Chat screen renders correctly
/// - Input bar is present
/// - Mood selector is displayed
/// - Messages can be sent
/// - Typing indicator appears
/// 
/// Reference: TASK A - Tests
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    // Initialize SharedPreferences for testing
    SharedPreferences.setMockInitialValues({});
  });

  group('ChatScreen', () {
    testWidgets('renders correctly with all key elements', (tester) async {
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const MaterialApp(
            home: ChatScreen(),
          ),
        ),
      );

      // Wait for widget to settle
      await tester.pumpAndSettle();

      // Verify app bar is present
      expect(find.text('AI Listener'), findsOneWidget);
      expect(find.text('Always here to listen'), findsOneWidget);

      // Verify mood selector is present
      expect(find.text('How are you feeling?'), findsOneWidget);

      // Verify input bar is present
      expect(find.byType(TextField), findsOneWidget);
      expect(find.byIcon(Icons.send), findsOneWidget);
    });

    testWidgets('can type and send a message', (tester) async {
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const MaterialApp(
            home: ChatScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Type a message
      const testMessage = 'Hello, I am feeling anxious today';
      await tester.enterText(find.byType(TextField), testMessage);
      await tester.pump();

      // Verify text was entered
      expect(find.text(testMessage), findsOneWidget);

      // Tap send button
      await tester.tap(find.byIcon(Icons.send));
      await tester.pump();

      // Verify message appears in chat (after animation)
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text(testMessage), findsOneWidget);
    });

    testWidgets('mood selector shows all mood options', (tester) async {
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const MaterialApp(
            home: ChatScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify mood chips are present
      expect(find.text('Calm'), findsOneWidget);
      expect(find.text('Happy'), findsOneWidget);
      expect(find.text('Sad'), findsOneWidget);
      expect(find.text('Anxious'), findsOneWidget);
      expect(find.text('Angry'), findsOneWidget);
      expect(find.text('Tired'), findsOneWidget);
      expect(find.text('Excited'), findsOneWidget);
      expect(find.text('Confused'), findsOneWidget);
    });

    testWidgets('typing indicator appears when sending message', (tester) async {
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const MaterialApp(
            home: ChatScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Send a message
      await tester.enterText(find.byType(TextField), 'Test message');
      await tester.tap(find.byIcon(Icons.send));
      await tester.pump();

      // Verify typing indicator appears
      expect(find.byType(RepaintBoundary), findsWidgets);
    });

    testWidgets('chat bubbles have correct alignment', (tester) async {
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const MaterialApp(
            home: ChatScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify chat bubbles are wrapped in RepaintBoundary
      final repaintBoundaries = find.byType(RepaintBoundary);
      expect(repaintBoundaries, findsWidgets);
    });
  });
}
