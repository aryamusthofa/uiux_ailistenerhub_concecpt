import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ai_curhat_app/presentation/widgets/premium/premium_upsell_modal.dart';
import 'package:ai_curhat_app/presentation/providers/premium_provider.dart';

/// Widget tests for PremiumUpsellModal.
/// 
/// Tests verify:
/// - Modal renders correctly
/// - Pricing options are displayed
/// - Trial button works
/// - Purchase button works
/// 
/// Reference: TASK 6 - Tests & QA
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  group('PremiumUpsellModal', () {
    testWidgets('renders with all key elements', (tester) async {
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () {
                      PremiumUpsellModal.show(context);
                    },
                    child: const Text('Show Modal'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      // Tap button to show modal
      await tester.tap(find.text('Show Modal'));
      await tester.pumpAndSettle();

      // Verify header
      expect(find.text('Unlock Premium'), findsOneWidget);
      expect(find.textContaining('Get access to'), findsOneWidget);

      // Verify features
      expect(find.text('Exclusive Themes'), findsOneWidget);
      expect(find.text('Premium Animations'), findsOneWidget);
      expect(find.text('Advanced Aurora'), findsOneWidget);

      // Verify pricing options
      expect(find.text('Yearly'), findsOneWidget);
      expect(find.text('Monthly'), findsOneWidget);
      expect(find.text('BEST VALUE'), findsOneWidget);
      expect(find.text('Save 40%'), findsOneWidget);

      // Verify CTA buttons
      expect(find.text('Continue'), findsOneWidget);
      expect(find.text('Start 7-Day Free Trial'), findsOneWidget);

      // Verify terms
      expect(find.textContaining('Cancel anytime'), findsOneWidget);
    });

    testWidgets('can select different pricing options', (tester) async {
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () {
                      PremiumUpsellModal.show(context);
                    },
                    child: const Text('Show Modal'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      // Show modal
      await tester.tap(find.text('Show Modal'));
      await tester.pumpAndSettle();

      // Tap Monthly option
      await tester.tap(find.text('Monthly'));
      await tester.pump();

      // Verify Monthly is now selected (check icon)
      expect(find.byIcon(Icons.check), findsOneWidget);
    });

    testWidgets('start trial button triggers callback', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      bool trialStarted = false;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () {
                      PremiumUpsellModal.show(
                        context,
                        onStartTrial: () {
                          trialStarted = true;
                        },
                      );
                    },
                    child: const Text('Show Modal'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      // Show modal
      await tester.tap(find.text('Show Modal'));
      await tester.pumpAndSettle();

      // Tap trial button
      await tester.tap(find.text('Start 7-Day Free Trial'));
      await tester.pump();

      // Verify callback was triggered
      expect(trialStarted, true);
    });

    testWidgets('custom title and subtitle are displayed', (tester) async {
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () {
                      PremiumUpsellModal.show(
                        context,
                        title: 'Custom Title',
                        subtitle: 'Custom subtitle text',
                      );
                    },
                    child: const Text('Show Modal'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      // Show modal
      await tester.tap(find.text('Show Modal'));
      await tester.pumpAndSettle();

      // Verify custom text
      expect(find.text('Custom Title'), findsOneWidget);
      expect(find.text('Custom subtitle text'), findsOneWidget);
    });
  });

  group('LockedThemeTile', () {
    testWidgets('renders with lock icon', (tester) async {
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: LockedThemeTile(
                themeName: 'Ocean Premium',
                previewColor: Colors.blue,
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify theme name
      expect(find.text('Ocean Premium'), findsOneWidget);

      // Verify lock icon
      expect(find.byIcon(Icons.lock), findsOneWidget);

      // Verify Premium label
      expect(find.text('Premium'), findsOneWidget);

      // Verify Unlock button (in medium/assertive variants)
      expect(find.text('Unlock'), findsOneWidget);
    });

    testWidgets('tap triggers onUnlock callback', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      bool unlocked = false;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: LockedThemeTile(
                themeName: 'Ocean Premium',
                previewColor: Colors.blue,
                onUnlock: () {
                  unlocked = true;
                },
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Tap the tile
      await tester.tap(find.text('Ocean Premium'));
      await tester.pump();

      // Verify callback was triggered
      expect(unlocked, true);
    });
  });

  group('PremiumStatusBadge', () {
    testWidgets('shows upgrade CTA for free users', (tester) async {
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: PremiumStatusBadge(),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify upgrade CTA
      expect(find.text('Unlock Premium'), findsOneWidget);
    });

    testWidgets('shows active badge for premium users', (tester) async {
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  return ElevatedButton(
                    onPressed: () async {
                      await ProviderScope.containerOf(context)
                          .read(premiumProvider.notifier)
                          .activatePremium(productId: 'test');
                    },
                    child: const Text('Activate Premium'),
                  );
                },
              ),
            ),
          ),
        ),
      );

      // Activate premium
      await tester.tap(find.text('Activate Premium'));
      await tester.pump();

      // Show badge
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: PremiumStatusBadge(),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify active badge
      expect(find.text('Premium Active'), findsOneWidget);
      expect(find.byIcon(Icons.verified), findsOneWidget);
    });
  });
}
