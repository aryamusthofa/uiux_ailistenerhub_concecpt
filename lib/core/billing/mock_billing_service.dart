import 'dart:async';
import 'dart:math' as math;

import 'billing_service.dart';

/// Mock Billing Service for Development and Testing
/// 
/// Simulates in-app purchase behavior without actual store calls.
/// Use this for:
/// - Local development
/// - Automated testing
/// - UI preview/testing
/// 
/// Reference: Deliverable B - Billing Abstraction
class MockBillingService implements BillingService {
  final _purchaseController = StreamController<PurchaseResult>.broadcast();
  final _purchases = <String, PurchaseResult>{};
  final _products = <String, ProductDetails>{};

  bool _isAvailable = true;
  bool _shouldSimulateError = false;

  /// Set to true to simulate purchase errors (for testing)
  set shouldSimulateError(bool value) => _shouldSimulateError = value;

  @override
  Future<void> initialize() async {
    // Simulate initialization delay
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Initialize mock products
    _products['ai_listener_premium_monthly'] = const ProductDetails(
      id: 'ai_listener_premium_monthly',
      title: 'Premium Monthly',
      description: 'Unlock all premium themes and features',
      price: '\$4.99',
      currencyCode: 'USD',
      type: ProductType.subscription,
    );
    
    _products['ai_listener_premium_yearly'] = const ProductDetails(
      id: 'ai_listener_premium_yearly',
      title: 'Premium Yearly',
      description: 'Best value - Save 40% with yearly billing',
      price: '\$29.99',
      currencyCode: 'USD',
      type: ProductType.subscription,
    );
    
    _products['ai_listener_premium_lifetime'] = const ProductDetails(
      id: 'ai_listener_premium_lifetime',
      title: 'Premium Lifetime',
      description: 'One-time purchase, lifetime access',
      price: '\$79.99',
      currencyCode: 'USD',
      type: ProductType.nonConsumable,
    );
  }

  @override
  Future<bool> isAvailable() async => _isAvailable;

  @override
  Future<List<ProductDetails>> queryProducts(Set<String> productIds) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return productIds
      .where((id) => _products.containsKey(id))
      .map((id) => _products[id]!)
      .toList();
  }

  @override
  Future<PurchaseResult> purchase(String productId) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));

    if (_shouldSimulateError) {
      final errorResult = PurchaseResult(
        productId: productId,
        purchaseId: 'mock_${_generateId()}',
        status: PurchaseStatus.error,
        errorMessage: 'Simulated purchase error',
      );
      _purchaseController.add(errorResult);
      return errorResult;
    }

    // Check if already purchased (non-consumable)
    if (_purchases.containsKey(productId) && 
        _products[productId]?.type != ProductType.consumable) {
      final errorResult = PurchaseResult(
        productId: productId,
        purchaseId: 'mock_${_generateId()}',
        status: PurchaseStatus.error,
        errorMessage: 'Item already purchased',
      );
      _purchaseController.add(errorResult);
      return errorResult;
    }

    // Create successful purchase
    final purchaseId = 'mock_${_generateId()}';
    final result = PurchaseResult(
      productId: productId,
      purchaseId: purchaseId,
      status: PurchaseStatus.purchased,
      purchaseDate: DateTime.now(),
      expiryDate: _calculateExpiry(productId),
    );

    _purchases[productId] = result;
    _purchaseController.add(result);

    return result;
  }

  @override
  Future<List<PurchaseResult>> restorePurchases() async {
    await Future.delayed(const Duration(seconds: 1));
    
    // Simulate restoring previous purchases
    final restored = _purchases.values.map((purchase) {
      return PurchaseResult(
        productId: purchase.productId,
        purchaseId: purchase.purchaseId,
        status: PurchaseStatus.restored,
        purchaseDate: purchase.purchaseDate,
        expiryDate: purchase.expiryDate,
      );
    }).toList();

    for (final result in restored) {
      _purchaseController.add(result);
    }

    return restored;
  }

  @override
  Stream<PurchaseResult> get purchaseStream => _purchaseController.stream;

  @override
  Future<void> completePurchase(String purchaseId) async {
    // In mock, purchases are auto-completed
    await Future.delayed(const Duration(milliseconds: 100));
  }

  @override
  void dispose() {
    _purchaseController.close();
  }

  /// Reset all purchases (for testing)
  void reset() {
    _purchases.clear();
  }

  /// Get all purchases (for testing)
  Map<String, PurchaseResult> get purchases => Map.unmodifiable(_purchases);

  String _generateId() {
    return math.Random().nextInt(1000000).toString().padLeft(6, '0');
  }

  DateTime? _calculateExpiry(String productId) {
    final product = _products[productId];
    if (product?.type != ProductType.subscription) return null;
    
    if (productId.contains('monthly')) {
      return DateTime.now().add(const Duration(days: 30));
    } else if (productId.contains('yearly')) {
      return DateTime.now().add(const Duration(days: 365));
    }
    return null;
  }
}

/// Production Billing Service (Placeholder)
/// 
/// This is a placeholder for the actual production implementation.
/// To integrate real billing:
/// 
/// 1. Add dependency: `in_app_purchase: ^3.1.11`
/// 2. Implement using InAppPurchase package
/// 3. Configure App Store / Play Store products
/// 4. Replace mock with production in main.dart
/// 
/// Example implementation:
/// ```dart
/// class ProductionBillingService implements BillingService {
///   final InAppPurchase _iap = InAppPurchase.instance;
///   
///   @override
///   Future<void> initialize() async {
///     await _iap.isAvailable();
///     _iap.purchaseStream.listen(_handlePurchaseUpdates);
///   }
///   
///   @override
///   Future<PurchaseResult> purchase(String productId) async {
///     final products = await queryProducts({productId});
///     if (products.isEmpty) throw Exception('Product not found');
///     
///     final purchaseParam = PurchaseParam(productDetails: products.first);
///     await _iap.buyNonConsumable(purchaseParam: purchaseParam);
///     
///     // Result comes through purchaseStream
///     return _waitForPurchaseResult(productId);
///   }
///   
///   // ... implement other methods
/// }
/// ```
class ProductionBillingService implements BillingService {
  @override
  Future<void> initialize() async {
    throw UnimplementedError(
      'ProductionBillingService not implemented. '
      'Use MockBillingService for development, '
      'then implement ProductionBillingService with in_app_purchase package.'
    );
  }

  @override
  Future<bool> isAvailable() async => false;

  @override
  Future<List<ProductDetails>> queryProducts(Set<String> productIds) async => [];

  @override
  Future<PurchaseResult> purchase(String productId) async {
    throw UnimplementedError('Use MockBillingService for development');
  }

  @override
  Future<List<PurchaseResult>> restorePurchases() async => [];

  @override
  Stream<PurchaseResult> get purchaseStream => const Stream.empty();

  @override
  Future<void> completePurchase(String purchaseId) async {}

  @override
  void dispose() {}
}
