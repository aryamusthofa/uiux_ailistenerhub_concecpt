import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../providers/theme_provider.dart';

/// Glassmorphism container widget with performance-optimized blur.
/// 
/// Design Philosophy:
/// - Selective blur usage (NOT on list items)
/// - Blur only on input bars, modals, and key UI elements
/// - GPU-efficient implementation
/// - Respects low power mode
/// 
/// Performance Features:
/// - Uses BackdropFilter selectively
/// - Falls back to solid colors in low power mode
/// - Minimal repaint boundaries
/// - Cached blur sigma values
/// 
/// Reference: Design Philosophy - Soft depth (subtle elevation, minimal glow)
class GlassContainer extends ConsumerWidget {
  /// The child widget to display inside the glass container.
  final Widget child;

  /// Border radius of the container.
  final BorderRadius? borderRadius;

  /// Padding inside the container.
  final EdgeInsetsGeometry? padding;

  /// Margin around the container.
  final EdgeInsetsGeometry? margin;

  /// Blur intensity (sigma value).
  /// 
  /// Higher values = more blur but more GPU cost.
  /// Recommended: 10-15 for optimal balance.
  final double blurSigma;

  /// Background opacity.
  /// 
  /// Higher values = more opaque background.
  /// Recommended: 0.1-0.2 for glass effect.
  final double backgroundOpacity;

  /// Border color.
  final Color? borderColor;

  /// Border width.
  final double borderWidth;

  /// Background color override.
  final Color? backgroundColor;

  /// Shadow elevation.
  final double elevation;

  /// Whether to disable blur in low power mode.
  final bool respectLowPowerMode;

  /// Width of the container.
  final double? width;

  /// Height of the container.
  final double? height;

  const GlassContainer({
    super.key,
    required this.child,
    this.borderRadius,
    this.padding,
    this.margin,
    this.blurSigma = 12.0,
    this.backgroundOpacity = 0.15,
    this.borderColor,
    this.borderWidth = 0.5,
    this.backgroundColor,
    this.elevation = 0,
    this.respectLowPowerMode = true,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isLowPowerMode = ref.watch(lowPowerModeProvider);
    final effectiveRadius = borderRadius ?? BorderRadius.circular(16);

    // In low power mode, use simplified rendering without blur
    if (respectLowPowerMode && isLowPowerMode) {
      return _buildLowPowerVariant(theme, effectiveRadius);
    }

    return ClipRRect(
      borderRadius: effectiveRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: blurSigma,
          sigmaY: blurSigma,
        ),
        child: Container(
          width: width,
          height: height,
          margin: margin,
          padding: padding,
          decoration: BoxDecoration(
            color: _getBackgroundColor(theme),
            borderRadius: effectiveRadius,
            border: Border.all(
              color: borderColor ?? theme.colorScheme.onSurface.withValues(
                alpha: 0.1,
              ),
              width: borderWidth,
            ),
            boxShadow: elevation > 0
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1 * elevation),
                    blurRadius: elevation * 4,
                    offset: Offset(0, elevation * 2),
                  ),
                ]
              : null,
          ),
          child: child,
        ),
      ),
    );
  }

  /// Build low-power variant without blur.
  Widget _buildLowPowerVariant(ThemeData theme, BorderRadius radius) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withValues(
          alpha: backgroundOpacity * 2,
        ),
        borderRadius: radius,
        border: Border.all(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.05),
          width: borderWidth,
        ),
      ),
      child: child,
    );
  }

  Color _getBackgroundColor(ThemeData theme) {
    if (backgroundColor != null) {
      return backgroundColor!.withValues(alpha: backgroundOpacity);
    }
    return theme.colorScheme.surface.withValues(alpha: backgroundOpacity);
  }
}

/// Simplified glass chip for use in lists (NO blur for performance).
/// 
/// Use this for:
/// - Chat bubbles in lists
/// - Chip elements
/// - Any widget inside scrollable lists
class GlassChip extends ConsumerWidget {
  final Widget child;
  final Color? backgroundColor;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  const GlassChip({
    super.key,
    required this.child,
    this.backgroundColor,
    this.borderRadius,
    this.padding,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final effectiveRadius = borderRadius ?? BorderRadius.circular(20);

    Widget content = Container(
      padding: padding ?? const EdgeInsets.symmetric(
        horizontal: 16, 
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: backgroundColor ?? theme.colorScheme.surface.withValues(
          alpha: 0.7,
        ),
        borderRadius: effectiveRadius,
        border: Border.all(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
          width: 0.5,
        ),
      ),
      child: child,
    );

    if (onTap != null) {
      content = InkWell(
        onTap: onTap,
        borderRadius: effectiveRadius,
        child: content,
      );
    }

    return content;
  }
}

/// Glass input bar with blur effect.
/// 
/// This is the appropriate place to use blur as it's a fixed UI element
/// not inside a scrollable list.
class GlassInputBar extends ConsumerWidget {
  final Widget child;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  const GlassInputBar({
    super.key,
    required this.child,
    this.height,
    this.padding,
    this.margin,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isLowPowerMode = ref.watch(lowPowerModeProvider);

    return Container(
      margin: margin ?? const EdgeInsets.all(16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: isLowPowerMode
          ? _buildLowPowerVariant(theme)
          : BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
              child: _buildContent(theme),
            ),
      ),
    );
  }

  Widget _buildLowPowerVariant(ThemeData theme) {
    return _buildContent(theme, isLowPower: true);
  }

  Widget _buildContent(ThemeData theme, {bool isLowPower = false}) {
    return Container(
      height: height,
      padding: padding ?? const EdgeInsets.symmetric(
        horizontal: 8, 
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: isLowPower
          ? theme.colorScheme.surface.withValues(alpha: 0.9)
          : theme.colorScheme.surface.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: theme.colorScheme.onSurface.withValues(
            alpha: isLowPower ? 0.1 : 0.15,
          ),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Glass modal bottom sheet with blur.
/// 
/// Appropriate for modals and dialogs.
class GlassModal extends StatelessWidget {
  final Widget child;
  final double? maxHeight;
  final EdgeInsetsGeometry? padding;

  const GlassModal({
    super.key,
    required this.child,
    this.maxHeight,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(24),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: maxHeight ?? MediaQuery.of(context).size.height * 0.8,
          ),
          padding: padding ?? const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface.withValues(alpha: 0.85),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(24),
            ),
            border: Border.all(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.1),
              width: 0.5,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
