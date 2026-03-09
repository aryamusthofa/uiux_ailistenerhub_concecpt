# Billing Integration Guide

**For:** AI Listener Hub Premium Features  
**Date:** February 20, 2026

---

## Quick Start

This guide explains how to integrate real in-app purchase billing into the premium UI.

---

## Step 1: Add Dependencies

Add to `pubspec.yaml`:

```yaml
dependencies:
  in_app_purchase: ^3.1.11
```

Run:
```bash
flutter pub get
```

---

## Step 2: Configure Store Products

### App Store (iOS)

1. Go to App Store Connect → Your App → Features → In-App Purchases
2. Create products with these IDs:
   - `ai_listener_premium_monthly` (Auto-Renewable Subscription)
   - `ai_listener_premium_yearly` (Auto-Renewable Subscription)
   - `ai_listener_premium_lifetime` (Non-Consumable)

### Play Store (Android)

1. Go to Google Play Console → Your App → Monetize → Products
2. Create products with same IDs as above
3. Upload a signed release APK first

---

## Step 3: Initialize Billing Service

Create `lib/core/services/billing_service.dart`:

```dart
import 'package:in_app_purchase/in_app_purchase.dart';

class BillingService {
  static final BillingService _instance = BillingService._internal();
  factory BillingService() => _instance;
  BillingService._internal();

  final InAppPurchase _iap = InAppPurchase.instance;
  bool _isAvailable = false;
  List<ProductDetails> _products = [];

  /// Initialize billing
  Future<void> initialize() async {
    _isAvailable = await _iap.isAvailable();
    if (!_isAvailable) return;

    // Query products
    const Set<String> productIds = {
      ProductConfig.premiumMonthly,
      ProductConfig.premiumYearly,
      ProductConfig.premiumLifetime,
    };

    final response = await _iap.queryProductDetails(productIds);
    _products = response.productDetails;

    // Listen to purchase updates
    _iap.purchaseStream.listen(_handlePurchaseUpdates);
  }

  /// Get product details
  ProductDetails? getProduct(String productId) {
    return _products.firstWhere(
      (p) => p.id == productId,
      orElse: () => null,
    );
  }

  /// Purchase a product
  Future<void> purchase(String productId) async {
    final product = getProduct(productId);
    if (product == null) throw Exception('Product not found');

    final purchaseParam = PurchaseParam(productDetails: product);

    if (productId == ProductConfig.premiumLifetime) {
      await _iap.buyNonConsumable(purchaseParam: purchaseParam);
    } else {
      await _iap.buyConsumable(purchaseParam: purchaseParam);
    }
  }

  /// Restore purchases
  Future<void> restorePurchases() async {
    await _iap.restorePurchases();
  }

  /// Handle purchase updates
  void _handlePurchaseUpdates(List<PurchaseDetails> purchases) {
    for (final purchase in purchases) {
      switch (purchase.status) {
        case PurchaseStatus.purchased:
          _verifyAndDeliver(purchase);
          break;
        case PurchaseStatus.error:
          _handleError(purchase);
          break;
        case PurchaseStatus.restored:
          _verifyAndDeliver(purchase);
          break;
        default:
          break;
      }
    }
  }

  Future<void> _verifyAndDeliver(PurchaseDetails purchase) async {
    // TODO: Verify receipt with your server
    // TODO: Deliver premium access
  }

  void _handleError(PurchaseDetails purchase) {
    // TODO: Handle purchase error
  }
}
```

---

## Step 4: Update Purchase Modal

Replace the placeholder in `premium_upsell_modal.dart`:

```dart
// Replace this:
// TODO: REPLACE WITH ACTUAL BILLING CALL
// ============================================
// PLACEHOLDER FOR BILLING INTEGRATION
// ...
// ============================================

// With this:
Future<void> _purchase() async {
  if (_selectedProductId == null) return;
  
  DeviceUtils.heavyHaptic();
  setState(() => _isLoading = true);

  // Log analytics
  _logAnalyticsEvent('premium_purchased_attempt', {
    'product_id': _selectedProductId,
  });

  try {
    await BillingService().purchase(_selectedProductId!);
    
    // Purchase successful - will be handled by purchase stream
    widget.onPurchase?.call();
    
  } catch (e) {
    // Show error
    if (mounted) {
      _showErrorToast('Purchase failed. Please try again.');
    }
  }

  setState(() => _isLoading = false);
}
```

---

## Step 5: Handle Purchase Success

Create a purchase handler:

```dart
// In main.dart or a dedicated service
void setupPurchaseHandler(WidgetRef ref) {
  InAppPurchase.instance.purchaseStream.listen((purchases) {
    for (final purchase in purchases) {
      if (purchase.status == PurchaseStatus.purchased) {
        // Activate premium
        ref.read(premiumProvider.notifier).activatePremium(
          productId: purchase.productID,
        );
        
        // Log analytics
        analytics.logPurchaseSuccess(
          productId: purchase.productID,
          source: 'purchase_modal',
        );
        
        // Show success
        showSuccessToast('Welcome to Premium!');
      }
    }
  });
}
```

---

## Step 6: Test Purchases

### iOS Testing

1. Create sandbox tester in App Store Connect
2. Sign in with sandbox account on device
3. Test purchases (no real charge)

### Android Testing

1. Add tester emails in Play Console → License Testing
2. Use internal testing track
3. Test purchases (real charge, but refundable)

---

## Common Issues

| Issue | Solution |
|-------|----------|
| Products not found | Check product IDs match exactly |
| Purchase fails | Ensure signed release build |
| Sandbox not working | Check sandbox tester email |
| Restore fails | Call `restorePurchases()` after init |

---

## Files to Modify

| File | Change |
|------|--------|
| `pubspec.yaml` | Add `in_app_purchase` dependency |
| `lib/core/services/billing_service.dart` | Create new |
| `lib/presentation/widgets/premium/premium_upsell_modal.dart` | Replace placeholder |
| `lib/main.dart` | Initialize billing service |

---

## Additional Resources

- [in_app_purchase package](https://pub.dev/packages/in_app_purchase)
- [Apple IAP Documentation](https://developer.apple.com/in-app-purchase/)
- [Google Play Billing](https://developer.android.com/google/play/billing)

---

**Note:** This is a basic integration guide. Production apps should add:
- Server-side receipt validation
- Purchase persistence across devices
- Subscription status checking
- Grace period handling
