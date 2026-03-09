import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/device_utils.dart';
import '../../providers/premium_provider.dart';
import '../fx/glass_container.dart';
import '../fx/premium_animations.dart';
import 'premium_upsell_modal.dart';

/// Upsell & Soft-Gate Pattern Components
/// 
/// Reference: TASK 5 - Upsell & Soft-Gate Patterns

// ============================================
// 1. LOCKED THEME TILE WITH SHIMMER
// ============================================

/// Locked theme tile with shimmer effect and unlock CTA.
/// 
/// Use in theme picker to indicate premium content.
class LockedThemeTile extends ConsumerWidget {
  final String themeName;
  final Color previewColor;
  final VoidCallback? onUnlock;

  const LockedThemeTile({
    super.key,
    required this.themeName,
    required this.previewColor,
    this.onUnlock,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final upsellVariant = ref.watch(upsellVariantProvider);

    return PremiumShimmer(
      isLocked: true,
      child: Material(
        color: theme.colorScheme.surface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () {
            DeviceUtils.lightHaptic();
            onUnlock?.call();
          },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.1),
              ),
            ),
            child: Row(
              children: [
                // Theme preview
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        previewColor,
                        previewColor.withValues(alpha: 0.7),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.lock,
                      color: Colors.white54,
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                
                // Theme info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        themeName,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.star,
                            size: 14,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Premium',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                // Unlock CTA
                if (upsellVariant != UpsellVariant.subtle)
                  ElevatedButton.icon(
                    onPressed: onUnlock,
                    icon: const Icon(Icons.lock_open, size: 16),
                    label: const Text('Unlock'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      textStyle: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                else
                  Icon(
                    Icons.chevron_right,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================
// 2. PREMIUM BADGE
// ============================================

/// Premium badge for personalization screen.
/// 
/// Shows current premium status with upgrade CTA.
class PremiumStatusBadge extends ConsumerWidget {
  final VoidCallback? onUpgrade;

  const PremiumStatusBadge({
    super.key,
    this.onUpgrade,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final premiumState = ref.watch(premiumProvider);
    final statusText = ref.watch(premiumStatusTextProvider);

    if (premiumState.isPremium) {
      // Active premium badge
      return _buildActivePremiumBadge(theme, statusText);
    } else if (premiumState.isTrialActive) {
      // Trial badge
      return _buildTrialBadge(theme, statusText, onUpgrade);
    } else {
      // Free plan - upgrade CTA
      return _buildUpgradeCTA(theme, onUpgrade);
    }
  }

  Widget _buildActivePremiumBadge(ThemeData theme, String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primary,
            theme.colorScheme.secondary,
          ],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.verified,
            size: 20,
            color: theme.colorScheme.onPrimary,
          ),
          const SizedBox(width: 8),
          Text(
            status,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrialBadge(ThemeData theme, String status, VoidCallback? onUpgrade) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.access_time,
            size: 20,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              status,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: onUpgrade,
            child: const Text('Upgrade'),
          ),
        ],
      ),
    );
  }

  Widget _buildUpgradeCTA(ThemeData theme, VoidCallback? onUpgrade) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onUpgrade,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: theme.colorScheme.primary.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.star_border,
                size: 20,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'Unlock Premium',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.arrow_forward,
                size: 16,
                color: theme.colorScheme.primary,
              ),
            ],
          ),
        ),
      ),
    )
    .animate(onPlay: (controller) => controller.repeat(reverse: true))
    .scaleXY(
      begin: 1.0,
      end: 1.02,
      duration: const Duration(seconds: 2),
    );
  }
}

// ============================================
// 3. PERSISTENT UPSELL BANNER
// ============================================

/// Non-intrusive persistent banner on Home screen.
/// 
/// Shows upgrade CTA without being fullscreen.
class PremiumUpsellBanner extends ConsumerStatefulWidget {
  final VoidCallback? onDismiss;

  const PremiumUpsellBanner({
    super.key,
    this.onDismiss,
  });

  @override
  ConsumerState<PremiumUpsellBanner> createState() => _PremiumUpsellBannerState();
}

class _PremiumUpsellBannerState extends ConsumerState<PremiumUpsellBanner> {
  bool _isVisible = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final premiumState = ref.watch(premiumProvider);
    final upsellVariant = ref.watch(upsellVariantProvider);

    // Don't show if premium or trial active
    if (premiumState.isPremium || premiumState.isTrialActive) {
      return const SizedBox.shrink();
    }

    // Don't show if dismissed
    if (!_isVisible) {
      return const SizedBox.shrink();
    }

    // Variant-based styling
    switch (upsellVariant) {
      case UpsellVariant.subtle:
        return const SizedBox.shrink(); // No banner in subtle variant
      case UpsellVariant.medium:
        return _buildMediumBanner(theme);
      case UpsellVariant.assertive:
        return _buildAssertiveBanner(theme);
    }
  }

  Widget _buildMediumBanner(ThemeData theme) {
    return GlassContainer(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.star,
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
                  'Unlock Premium Themes',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Try 7 days free',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => _showPremiumModal(context),
            child: const Text('Unlock'),
          ),
          IconButton(
            onPressed: () {
              setState(() => _isVisible = false);
              widget.onDismiss?.call();
            },
            icon: const Icon(Icons.close, size: 18),
          ),
        ],
      ),
    );
  }

  Widget _buildAssertiveBanner(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primary,
            theme.colorScheme.secondary,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.star,
                color: theme.colorScheme.onPrimary,
              ),
              const SizedBox(width: 8),
              Text(
                'Go Premium',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.onPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () {
                  setState(() => _isVisible = false);
                  widget.onDismiss?.call();
                },
                icon: Icon(
                  Icons.close,
                  color: theme.colorScheme.onPrimary.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Unlock exclusive themes, premium animations, and more.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onPrimary.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _showPremiumModal(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.onPrimary,
                    foregroundColor: theme.colorScheme.primary,
                  ),
                  child: const Text('Start Free Trial'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showPremiumModal(BuildContext context) {
    DeviceUtils.mediumHaptic();
    PremiumUpsellModal.show(
      context,
      onStartTrial: () async {
        await ref.read(premiumProvider.notifier).startTrial();
      },
    );
  }
}

// ============================================
// 4. FEATURE GATE OVERLAY
// ============================================

/// Overlay for premium-gated features.
/// 
/// Shows lock icon and upgrade CTA over locked content.
class PremiumFeatureGate extends ConsumerWidget {
  final Widget child;
  final String featureName;
  final String? featureDescription;
  final VoidCallback? onUnlock;

  const PremiumFeatureGate({
    super.key,
    required this.child,
    required this.featureName,
    this.featureDescription,
    this.onUnlock,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isPremium = ref.watch(isPremiumProvider);

    if (isPremium) {
      return child;
    }

    return Stack(
      children: [
        // Blurred child
        child,
        
        // Overlay
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.background.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.lock,
                      size: 32,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    featureName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (featureDescription != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      featureDescription!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: onUnlock,
                    icon: const Icon(Icons.star),
                    label: const Text('Unlock Premium'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================
// 5. TRIAL TEASER MODAL
// ============================================

/// Trial teaser modal shown after specific triggers.
/// 
/// Example: After 5 messages, after mood change, etc.
class TrialTeaserModal extends StatelessWidget {
  final VoidCallback? onStartTrial;
  final VoidCallback? onDismiss;

  const TrialTeaserModal({
    super.key,
    this.onStartTrial,
    this.onDismiss,
  });

  static Future<void> show(BuildContext context, {
    VoidCallback? onStartTrial,
    VoidCallback? onDismiss,
  }) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TrialTeaserModal(
        onStartTrial: onStartTrial,
        onDismiss: onDismiss,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GlassModal(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    theme.colorScheme.primary,
                    theme.colorScheme.secondary,
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.card_giftcard,
                size: 40,
                color: theme.colorScheme.onPrimary,
              ),
            ),
            const SizedBox(height: 24),
            
            // Title
            Text(
              'Try Premium Free for 7 Days',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            
            // Description
            Text(
              'Get unlimited access to all premium themes, enhanced animations, and exclusive features.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            
            // Benefits
            _buildBenefit(theme, Icons.palette, 'Exclusive Themes'),
            _buildBenefit(theme, Icons.animation, 'Premium Animations'),
            _buildBenefit(theme, Icons.water_drop, 'Advanced Aurora'),
            const SizedBox(height: 24),
            
            // CTA Buttons
            ElevatedButton(
              onPressed: onStartTrial,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Start Free Trial'),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: onDismiss,
              child: const Text('Maybe Later'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBenefit(ThemeData theme, IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(width: 12),
          Text(
            text,
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
