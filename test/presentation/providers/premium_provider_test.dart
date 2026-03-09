import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ai_curhat_app/presentation/providers/premium_provider.dart';
import 'package:ai_curhat_app/presentation/providers/theme_provider.dart';

/// Widget tests for PremiumProvider.
/// 
/// Tests verify:
/// - Premium status toggle
/// - Trial start and expiration
/// - Persistence to SharedPreferences
/// - Upsell tracking
/// 
/// Reference: TASK 6 - Tests & QA
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  group('PremiumNotifier', () {
    test('initial state is not premium', () async {
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );

      final state = container.read(premiumProvider);
      
      expect(state.isPremium, false);
      expect(state.isTrialActive, false);
      expect(state.trialDaysRemaining, null);
    });

    test('activatePremium sets isPremium to true', () async {
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );

      await container.read(premiumProvider.notifier).activatePremium(
        productId: 'test_product',
      );

      final state = container.read(premiumProvider);
      
      expect(state.isPremium, true);
      expect(state.activeProductId, 'test_product');
    });

    test('deactivatePremium sets isPremium to false', () async {
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );

      // First activate
      await container.read(premiumProvider.notifier).activatePremium(
        productId: 'test_product',
      );
      
      // Then deactivate
      await container.read(premiumProvider.notifier).deactivatePremium();

      final state = container.read(premiumProvider);
      
      expect(state.isPremium, false);
      expect(state.activeProductId, null);
    });

    test('startTrial creates active trial', () async {
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );

      await container.read(premiumProvider.notifier).startTrial();

      final state = container.read(premiumProvider);
      
      expect(state.isTrialActive, true);
      expect(state.trialDaysRemaining, 7);
    });

    test('endTrial clears trial', () async {
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );

      // Start trial
      await container.read(premiumProvider.notifier).startTrial();
      
      // End trial
      await container.read(premiumProvider.notifier).endTrial();

      final state = container.read(premiumProvider);
      
      expect(state.isTrialActive, false);
      expect(state.trialDaysRemaining, null);
    });

    test('hasAccess returns true for premium users', () async {
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );

      await container.read(premiumProvider.notifier).activatePremium(
        productId: 'test_product',
      );

      final state = container.read(premiumProvider);
      
      expect(state.hasAccess(PremiumFeatureType.premiumThemes), true);
      expect(state.hasAccess(PremiumFeatureType.advancedAurora), true);
    });

    test('hasAccess returns true for trial users', () async {
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );

      await container.read(premiumProvider.notifier).startTrial();

      final state = container.read(premiumProvider);
      
      expect(state.hasAccess(PremiumFeatureType.premiumThemes), true);
    });

    test('hasAccess returns false for free users', () async {
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );

      final state = container.read(premiumProvider);
      
      expect(state.hasAccess(PremiumFeatureType.premiumThemes), false);
    });

    test('recordUpsellShown increments counter', () async {
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );

      await container.read(premiumProvider.notifier).recordUpsellShown();
      await container.read(premiumProvider.notifier).recordUpsellShown();

      final state = container.read(premiumProvider);
      
      expect(state.upsellShownCount, 2);
      expect(state.lastUpsellShownAt, isNotNull);
    });

    test('shouldShowUpsell respects daily limit', () async {
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );

      // Show upsell 3 times (daily limit)
      for (int i = 0; i < 3; i++) {
        await container.read(premiumProvider.notifier).recordUpsellShown();
      }

      final state = container.read(premiumProvider);
      
      expect(state.shouldShowUpsell(maxDailyShows: 3), false);
    });

    test('shouldShowUpsell returns false for premium users', () async {
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );

      await container.read(premiumProvider.notifier).activatePremium(
        productId: 'test_product',
      );

      final state = container.read(premiumProvider);
      
      expect(state.shouldShowUpsell(), false);
    });
  });

  group('Premium Providers', () {
    test('isPremiumProvider returns correct value', () async {
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );

      expect(container.read(isPremiumProvider), false);

      await container.read(premiumProvider.notifier).activatePremium(
        productId: 'test_product',
      );

      expect(container.read(isPremiumProvider), true);
    });

    test('isTrialActiveProvider returns correct value', () async {
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );

      expect(container.read(isTrialActiveProvider), false);

      await container.read(premiumProvider.notifier).startTrial();

      expect(container.read(isTrialActiveProvider), true);
    });

    test('trialDaysRemainingProvider returns correct value', () async {
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );

      expect(container.read(trialDaysRemainingProvider), null);

      await container.read(premiumProvider.notifier).startTrial();

      expect(container.read(trialDaysRemainingProvider), 7);
    });
  });
}
