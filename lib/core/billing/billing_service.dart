import 'package:flutter/material.dart';

/// Billing Service Interface
/// 
/// Abstract interface for in-app purchase operations.
/// Implementations:
/// - [MockBillingService] for development/testing
/// - [ProductionBillingService] for production (to be implemented)
/// 
/// Reference: Deliverable B - Billing Abstraction
abstract class BillingService {
  /// Initialize the billing service
  Future<void> initialize();

  /// Check if billing is available on this device
  Future<bool> isAvailable();

  /// Query product details from store
  Future<List<ProductDetails>> queryProducts(Set<String> productIds);

  /// Purchase a product
  /// 
  /// [productId] - The product ID to purchase
  /// Returns purchase result with status
  Future<PurchaseResult> purchase(String productId);

  /// Restore previous purchases
  Future<List<PurchaseResult>> restorePurchases();

  /// Get purchase stream for listening to updates
  Stream<PurchaseResult> get purchaseStream;

  /// Complete a purchase (acknowledge/deliver)
  Future<void> completePurchase(String purchaseId);

  /// Dispose resources
  void dispose();
}

/// Product details from store
class ProductDetails {
  final String id;
  final String title;
  final String description;
  final String price;
  final String currencyCode;
  final ProductType type;

  const ProductDetails({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.currencyCode,
    required this.type,
  });
}

/// Product types
enum ProductType {
  consumable,
  nonConsumable,
  subscription,
}

/// Purchase result
class PurchaseResult {
  final String productId;
  final String purchaseId;
  final PurchaseStatus status;
  final String? errorMessage;
  final DateTime? purchaseDate;
  final DateTime? expiryDate;

  const PurchaseResult({
    required this.productId,
    required this.purchaseId,
    required this.status,
    this.errorMessage,
    this.purchaseDate,
    this.expiryDate,
  });

  bool get isSuccess => status == PurchaseStatus.purchased || status == PurchaseStatus.restored;
  bool get isPending => status == PurchaseStatus.pending;
  bool get isError => status == PurchaseStatus.error;
}

/// Purchase status
enum PurchaseStatus {
  pending,
  purchased,
  restored,
  error,
  cancelled,
}

/// Billing service provider
/// 
/// Use this provider to access billing functionality throughout the app.
/// Replace with actual implementation when ready for production.
/// 
/// Example usage:
/// ```dart
/// final billingService = ref.watch(billingServiceProvider);
/// final result = await billingService.purchase(ProductConfig.premiumYearly);
/// if (result.isSuccess) {
///   // Grant premium access
/// }
/// ```
class BillingServiceProvider extends ChangeNotifier {
  BillingService? _service;
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;

  /// Initialize with specific implementation
  Future<void> initialize(BillingService service) async {
    _service = service;
    await _service!.initialize();
    _isInitialized = true;
    notifyListeners();
  }

  /// Get the billing service
  /// 
  /// Throws if not initialized
  BillingService get service {
    if (_service == null) {
      throw StateError('BillingService not initialized. Call initialize() first.');
    }
    return _service!;
  }

  /// Convenience method to purchase
  Future<PurchaseResult> purchase(String productId) async {
    return service.purchase(productId);
  }

  /// Convenience method to restore
  Future<List<PurchaseResult>> restorePurchases() async {
    return service.restorePurchases();
  }

  @override
  void dispose() {
    _service?.dispose();
    super.dispose();
  }
}

/// Global billing service provider instance
final billingServiceProvider = BillingServiceProvider();
