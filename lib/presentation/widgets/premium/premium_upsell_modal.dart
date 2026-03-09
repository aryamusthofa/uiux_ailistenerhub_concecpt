import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/products.dart';
import '../../../core/utils/device_utils.dart';
import '../../providers/premium_provider.dart';
import '../fx/glass_container.dart';

/// Premium upsell modal (bottom sheet).
/// 
/// Shows premium features, pricing, and CTA buttons.
/// 
/// Reference: TASK 4 - Purchase Flow UI
class PremiumUpsellModal extends ConsumerStatefulWidget {
  final String? title;
  final String? subtitle;
  final VoidCallback? onStartTrial;
  final VoidCallback? onPurchase;

  const PremiumUpsellModal({
    super.key,
    this.title,
    this.subtitle,
    this.onStartTrial,
    this.onPurchase,
  });

  /// Show the modal as a bottom sheet.
  static Future<void> show(
    BuildContext context, {
    String? title,
    String? subtitle,
    VoidCallback? onStartTrial,
    VoidCallback? onPurchase,
  }) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => PremiumUpsellModal(
        title: title,
        subtitle: subtitle,
        onStartTrial: onStartTrial,
        onPurchase: onPurchase,
      ),
    );
  }

  @override
  ConsumerState<PremiumUpsellModal> createState() => _PremiumUpsellModalState();
}

class _PremiumUpsellModalState extends ConsumerState<PremiumUpsellModal> {
  bool _isLoading = false;
  String? _selectedProductId;

  @override
  void initState() {
    super.initState();
    _selectedProductId = ProductConfig.premiumYearly; // Default to yearly
    
    // Log analytics event
    _logAnalyticsEvent('premium_viewed', {
      'source': 'upsell_modal',
    });
  }

  void _logAnalyticsEvent(String eventName, Map<String, dynamic> parameters) {
    // TODO: Replace with actual analytics
    debugPrint('[Analytics] $eventName: $parameters');
  }

  Future<void> _startTrial() async {
    DeviceUtils.mediumHaptic();
    
    setState(() => _isLoading = true);
    
    // Log analytics
    _logAnalyticsEvent('premium_trial_started', {
      'source': 'upsell_modal',
    });

    // Call the callback
    widget.onStartTrial?.call();

    // Show success toast
    if (mounted) {
      _showSuccessToast('Trial started! Enjoy premium for 7 days.');
    }

    setState(() => _isLoading = false);
  }

  Future<void> _purchase() async {
    if (_selectedProductId == null) return;
    
    DeviceUtils.heavyHaptic();
    
    setState(() => _isLoading = true);

    // Log analytics
    _logAnalyticsEvent('premium_purchased_attempt', {
      'product_id': _selectedProductId,
    });

    // TODO: REPLACE WITH ACTUAL BILLING CALL
    // ============================================
    // PLACEHOLDER FOR BILLING INTEGRATION
    // 
    // Example implementation:
    // final purchaseResult = await InAppPurchase.instance.buyNonConsumable(
    //   purchaseParam: PurchaseParam(
    //     productDetails: productDetails,
    //   ),
    // );
    // 
    // Expected params:
    // - productId: _selectedProductId (String)
    // - callback: (success) => handle result
    // ============================================

    // Simulate purchase for demo
    await Future.delayed(const Duration(seconds: 2));

    // Call the callback
    widget.onPurchase?.call();

    // Show success
    if (mounted) {
      _logAnalyticsEvent('premium_purchased_success', {
        'product_id': _selectedProductId,
      });
      _showSuccessToast('Welcome to Premium!');
      Navigator.pop(context);
    }

    setState(() => _isLoading = false);
  }

  void _showSuccessToast(String message) {
    final theme = Theme.of(context);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.check_circle,
              color: theme.colorScheme.onPrimary,
            ),
            const SizedBox(width: 12),
            Text(message),
          ],
        ),
        backgroundColor: theme.colorScheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return GlassModal(
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomPadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              // Header
              _buildHeader(theme),
              const SizedBox(height: 24),
              
              // Features list
              _buildFeaturesList(theme),
              const SizedBox(height: 24),
              
              // Pricing options
              _buildPricingOptions(theme),
              const SizedBox(height: 24),
              
              // CTA Buttons
              _buildCTAButtons(theme),
              const SizedBox(height: 16),
              
              // Terms
              _buildTerms(theme),
            ],
          ),
        ),
      ),
    ).animate().slideY(
      begin: 1,
      end: 0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Column(
      children: [
        // Premium badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                theme.colorScheme.primary,
                theme.colorScheme.secondary,
              ],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.star,
                size: 16,
                color: theme.colorScheme.onPrimary,
              ),
              const SizedBox(width: 8),
              Text(
                'PREMIUM',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onPrimary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        
        // Title
        Text(
          widget.title ?? 'Unlock Premium',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        
        // Subtitle
        Text(
          widget.subtitle ?? 
            'Get access to exclusive themes, premium animations, and more',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildFeaturesList(ThemeData theme) {
    return Column(
      children: ProductConfig.premiumFeatures.map((feature) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  feature.icon,
                  size: 20,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      feature.title,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      feature.description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.check_circle,
                size: 20,
                color: theme.colorScheme.primary,
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPricingOptions(ThemeData theme) {
    return Column(
      children: [
        // Yearly option (recommended)
        _PricingOption(
          productId: ProductConfig.premiumYearly,
          title: 'Yearly',
          price: PricingPlaceholders.yearly,
          subtitle: PricingPlaceholders.yearlyMonthlyEquivalent,
          badge: 'BEST VALUE',
          savings: 'Save 40%',
          isSelected: _selectedProductId == ProductConfig.premiumYearly,
          onTap: () {
            DeviceUtils.lightHaptic();
            setState(() {
              _selectedProductId = ProductConfig.premiumYearly;
            });
          },
        ),
        const SizedBox(height: 12),
        
        // Monthly option
        _PricingOption(
          productId: ProductConfig.premiumMonthly,
          title: 'Monthly',
          price: PricingPlaceholders.monthly,
          isSelected: _selectedProductId == ProductConfig.premiumMonthly,
          onTap: () {
            DeviceUtils.lightHaptic();
            setState(() {
              _selectedProductId = ProductConfig.premiumMonthly;
            });
          },
        ),
      ],
    );
  }

  Widget _buildCTAButtons(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Primary CTA - Purchase
        ElevatedButton(
          onPressed: _isLoading ? null : _purchase,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: theme.colorScheme.onPrimary,
          ),
          child: _isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(Colors.white),
                ),
              )
            : const Text(
                'Continue',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
        ),
        const SizedBox(height: 12),
        
        // Secondary CTA - Start Trial
        OutlinedButton(
          onPressed: _isLoading ? null : _startTrial,
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            side: BorderSide(
              color: theme.colorScheme.primary.withValues(alpha: 0.5),
            ),
          ),
          child: Text(
            'Start 7-Day Free Trial',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.primary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTerms(ThemeData theme) {
    return Text(
      'Cancel anytime. Subscription auto-renews unless cancelled.\n'
      'Terms apply.',
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
      ),
      textAlign: TextAlign.center,
    );
  }
}

/// Pricing option widget.
class _PricingOption extends StatelessWidget {
  final String productId;
  final String title;
  final String price;
  final String? subtitle;
  final String? badge;
  final String? savings;
  final bool isSelected;
  final VoidCallback onTap;

  const _PricingOption({
    required this.productId,
    required this.title,
    required this.price,
    this.subtitle,
    this.badge,
    this.savings,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected
              ? theme.colorScheme.primary.withValues(alpha: 0.1)
              : theme.colorScheme.surface.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurface.withValues(alpha: 0.1),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              // Selection indicator
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurface.withValues(alpha: 0.3),
                    width: 2,
                  ),
                  color: isSelected
                    ? theme.colorScheme.primary
                    : Colors.transparent,
                ),
                child: isSelected
                  ? Icon(
                      Icons.check,
                      size: 16,
                      color: theme.colorScheme.onPrimary,
                    )
                  : null,
              ),
              const SizedBox(width: 12),
              
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (badge != null) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              badge!,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                  ],
                ),
              ),
              
              // Price
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    price,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (savings != null)
                    Text(
                      savings!,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
