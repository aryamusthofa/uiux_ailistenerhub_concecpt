# Handoff Checklist for Release Engineer

**Project:** AI Listener Hub  
**Version:** 1.0.0  
**Date:** February 20, 2026

---

## Pre-Flight Checks

### 1. Code Quality

```bash
# Run analyzer
cd /path/to/project
flutter analyze

# Expected: 0 errors, < 5 warnings
```

### 2. Run Tests

```bash
# Unit tests
flutter test

# Expected: All tests pass
```

### 3. Integration Tests

```bash
# Integration tests with mock billing
flutter test integration_test/

# Expected: Purchase flow passes, scroll stress 55+ FPS
```

### 4. Golden Tests

```bash
# Update goldens (if needed)
flutter test --update-goldens test/golden/

# Verify no unexpected diffs
flutter test test/golden/
```

---

## Profiling Steps

### Device Setup

1. Use a mid-tier device (e.g., Xiaomi Redmi Note 10, Samsung A52)
2. Enable Developer Options
3. Enable GPU profiling
4. Clear app data

### Capture Performance Trace

```bash
# Build profile version
flutter run --profile --trace-startup

# In DevTools:
# 1. Open Performance tab
# 2. Click Record
# 3. Perform actions:
#    - Scroll through 100 messages
#    - Open/close premium modal
#    - Switch themes
#    - Change mood
# 4. Stop recording
# 5. Export timeline

# Expected results:
# - Scroll: 55-60 FPS
# - Modal: 58-60 FPS
# - No jank frames
```

### Memory Profiling

```bash
# In DevTools Memory tab:
# 1. Take heap snapshot at app start
# 2. Navigate to chat, take snapshot
# 3. Scroll 100 messages, take snapshot
# 4. Compare allocations

# Expected:
# - Memory growth < 50MB over 30 min
# - No memory leaks
```

---

## Billing Integration

### Step 1: Add Dependency

```bash
flutter pub add in_app_purchase
```

### Step 2: Implement ProductionBillingService

Create `lib/core/billing/production_billing_service.dart`:

```dart
import 'package:in_app_purchase/in_app_purchase.dart';
import 'billing_service.dart';

class ProductionBillingService implements BillingService {
  final InAppPurchase _iap = InAppPurchase.instance;
  
  @override
  Future<void> initialize() async {
    await _iap.isAvailable();
    _iap.purchaseStream.listen(_handlePurchaseUpdates);
  }
  
  @override
  Future<PurchaseResult> purchase(String productId) async {
    final ProductDetailsResponse response = await _iap.queryProductDetails({productId});
    if (response.notFoundIDs.isNotEmpty) {
      throw Exception('Product not found: $productId');
    }
    
    final purchaseParam = PurchaseParam(
      productDetails: response.productDetails.first,
    );
    
    await _iap.buyNonConsumable(purchaseParam: purchaseParam);
    
    // Wait for purchase update
    return _waitForPurchaseResult(productId);
  }
  
  // ... implement remaining methods
}
```

### Step 3: Update main.dart

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize billing
  final billingService = ProductionBillingService();
  await billingService.initialize();
  billingServiceProvider.initialize(billingService);
  
  runApp(...);
}
```

### Step 4: Configure Store Products

**App Store:**
1. Go to App Store Connect → Features → In-App Purchases
2. Create products with IDs from `lib/core/config/products.dart`
3. Add pricing and descriptions

**Play Store:**
1. Go to Play Console → Monetize → Products
2. Create products with same IDs
3. Upload signed APK first

### Step 5: Test Sandbox Purchases

**iOS:**
- Create sandbox tester in App Store Connect
- Sign in with sandbox account on device
- Test purchases (no real charge)

**Android:**
- Add tester emails in Play Console
- Use internal testing track
- Test purchases (refundable)

---

## Store Assets Upload

### iOS App Store Connect

1. **App Information**
   - Name: AI Listener Hub
   - Subtitle: Your AI Wellness Companion
   - Category: Health & Fitness

2. **Pricing and Availability**
   - Price: Free with IAP
   - Available: All countries

3. **App Preview and Screenshots**
   - Upload 8 screenshots (see STORE_SUBMISSION_GUIDE.md)
   - Optional: App preview video (15-30 sec)

4. **Promotional Text**
   - Short: "AI-powered emotional support"
   - Long: See STORE_SUBMISSION_GUIDE.md

5. **Keywords**
   ```
   AI chat, mental health, mood tracker, wellness, therapy
   ```

6. **Support URL**
   - https://ailistenerhub.com/support

7. **Marketing URL**
   - https://ailistenerhub.com

8. **Privacy Policy URL**
   - https://ailistenerhub.com/privacy

### Google Play Console

1. **Store Listing**
   - Title: AI Listener Hub
   - Short description: See STORE_SUBMISSION_GUIDE.md
   - Full description: See STORE_SUBMISSION_GUIDE.md

2. **Graphic Assets**
   - Screenshots: 8 images
   - Feature graphic: 1024x500
   - Promo video: Optional

3. **Categorization**
   - Category: Health & Fitness
   - Tags: Mental Health, Wellness, AI

4. **Contact Details**
   - Email: support@ailistenerhub.com
   - Website: https://ailistenerhub.com

5. **Privacy Policy**
   - URL: https://ailistenerhub.com/privacy

---

## Smoke Test Script for QA

### Test 1: App Launch

```
1. Install app
2. Launch app
3. Verify splash screen appears
4. Verify home screen loads
5. Check for crashes

Expected: App launches without errors
```

### Test 2: Mood Selection

```
1. On home screen, tap a mood
2. Verify background color changes
3. Verify haptic feedback
4. Tap "Start Chatting"

Expected: Mood selected, navigation works
```

### Test 3: Chat Functionality

```
1. Type a message
2. Tap send
3. Verify message appears
4. Wait for AI response
5. Verify response appears

Expected: Chat works, AI responds
```

### Test 4: Premium Upsell

```
1. Go to Settings
2. Tap a locked theme
3. Verify upsell modal appears
4. Tap "Start Free Trial"
5. Verify trial starts
6. Verify theme unlocks

Expected: Trial flow works
```

### Test 5: Theme Switching

```
1. Go to Settings
2. Tap different themes
3. Verify theme changes
4. Check contrast and readability

Expected: All themes work, good contrast
```

### Test 6: Performance

```
1. Open chat
2. Rapid scroll through messages
3. Check for lag/jank
4. Monitor FPS (should be 55+)

Expected: Smooth scrolling
```

### Test 7: Accessibility

```
1. Enable TalkBack/VoiceOver
2. Navigate through app
3. Verify all elements have labels
4. Verify focus order is logical

Expected: Screen reader works
```

### Test 8: Localization

```
1. Change device language to Indonesian
2. Relaunch app
3. Verify UI is in Indonesian
4. Check for untranslated strings

Expected: Full Indonesian support
```

---

## Post-Launch Monitoring

### Firebase Setup

1. Add Firebase to project
2. Enable Crashlytics
3. Enable Analytics
4. Set up alerts

### Key Metrics to Monitor

| Metric | Target | Alert If |
|--------|--------|----------|
| Crash-free rate | > 99% | < 98% |
| Daily active users | - | Track trend |
| Premium conversion | > 2% | < 1% |
| Trial start rate | > 5% | < 3% |
| Average session | > 3 min | < 2 min |

### Review Response

- Respond to all reviews within 24 hours
- Thank positive reviews
- Address negative reviews professionally
- Track common issues

---

## Rollback Plan

If critical issues are found:

1. **Immediate:** Pause rollout in Play Console/App Store Connect
2. **Within 1 hour:** Assess issue severity
3. **Within 4 hours:** Deploy hotfix if possible
4. **Within 24 hours:** Submit updated build

---

## Contact Information

| Role | Contact |
|------|---------|
| Engineering | dev@ailistenerhub.com |
| Product | product@ailistenerhub.com |
| Support | support@ailistenerhub.com |
| Legal | legal@ailistenerhub.com |

---

**Handoff Date:** ___________  
**Release Engineer:** ___________  
**QA Lead:** ___________  
**Sign-off:** ___________
