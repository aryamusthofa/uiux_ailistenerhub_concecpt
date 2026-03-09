/// Product configuration for In-App Purchases.
/// 
/// This file contains all product IDs and pricing information
/// for the freemium/premium model.
/// 
/// NOTE: These are placeholder IDs. Replace with actual App Store/
/// Play Store product IDs when configuring billing.
/// 
/// Reference: TASK 4 - Purchase Flow UI
class ProductConfig {
  ProductConfig._();

  // ============================================
  // SUBSCRIPTION PRODUCTS
  // ============================================
  
  /// Monthly subscription product ID
  static const String premiumMonthly = 'ai_listener_premium_monthly';
  
  /// Yearly subscription product ID (with savings)
  static const String premiumYearly = 'ai_listener_premium_yearly';
  
  /// Lifetime purchase product ID (one-time)
  static const String premiumLifetime = 'ai_listener_premium_lifetime';

  // ============================================
  // TRIAL CONFIGURATION
  // ============================================
  
  /// Trial period duration
  static const Duration trialDuration = Duration(days: 7);
  
  /// Trial product ID (for analytics)
  static const String trialProductId = 'ai_listener_trial';

  // ============================================
  // PRODUCT DETAILS (UI Display)
  // ============================================
  
  /// Get product display name
  static String getProductName(String productId) {
    switch (productId) {
      case premiumMonthly:
        return 'Premium Monthly';
      case premiumYearly:
        return 'Premium Yearly';
      case premiumLifetime:
        return 'Premium Lifetime';
      default:
        return 'Premium';
    }
  }
  
  /// Get product description
  static String getProductDescription(String productId) {
    switch (productId) {
      case premiumMonthly:
        return 'Unlock all premium themes and features';
      case premiumYearly:
        return 'Best value - Save 40% with yearly billing';
      case premiumLifetime:
        return 'One-time purchase, lifetime access';
      default:
        return 'Unlock premium features';
    }
  }
  
  /// Get savings percentage (for display)
  static int? getSavingsPercent(String productId) {
    switch (productId) {
      case premiumYearly:
        return 40;
      default:
        return null;
    }
  }

  // ============================================
  // FEATURE LIST (for purchase modal)
  // ============================================
  
  /// List of premium features to display
  static const List<PremiumFeature> premiumFeatures = [
    PremiumFeature(
      icon: Icons.palette,
      title: 'Exclusive Themes',
      description: 'Ocean Premium, Aurora Luxe & more',
    ),
    PremiumFeature(
      icon: Icons.animation,
      title: 'Premium Animations',
      description: 'Enhanced micro-interactions & effects',
    ),
    PremiumFeature(
      icon: Icons.water_drop,
      title: 'Advanced Aurora',
      description: 'Dynamic backgrounds that respond to mood',
    ),
    PremiumFeature(
      icon: Icons.psychology,
      title: 'AI Personality',
      description: 'Customize AI response style',
    ),
    PremiumFeature(
      icon: Icons.cloud_upload,
      title: 'Cloud Backup',
      description: 'Secure encrypted backup (coming soon)',
    ),
    PremiumFeature(
      icon: Icons.block,
      title: 'Ad-Free Experience',
      description: 'No interruptions, pure focus',
    ),
  ];
}

/// Premium feature model for UI display
class PremiumFeature {
  final IconData icon;
  final String title;
  final String description;
  
  const PremiumFeature({
    required this.icon,
    required this.title,
    required this.description,
  });
}

/// Pricing placeholders (replace with actual prices from store)
/// 
/// These are shown before actual prices are loaded from the store.
class PricingPlaceholders {
  static const String monthly = '\$4.99/month';
  static const String yearly = '\$29.99/year';
  static const String lifetime = '\$79.99 one-time';
  static const String yearlyMonthlyEquivalent = '\$2.50/month';
}
