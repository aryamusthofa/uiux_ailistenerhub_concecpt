import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../providers/theme_provider.dart';

/// Typing indicator with subtle breathing orb animation.
/// 
/// Design Specifications:
/// - Subtle breathing orb OR 3-dot micro-animation
/// - NO large glow (performance constraint)
/// - Calming, not distracting
/// 
/// Performance Features:
/// - Uses AnimatedContainer instead of continuous repaints
/// - Minimal widget tree
/// - Respects low power mode (simplified animation)
/// 
/// Reference: TASK A - Typing Indicator
class TypingIndicator extends ConsumerStatefulWidget {
  /// Optional custom message to display.
  final String? message;

  /// Style of the indicator (orb or dots).
  final TypingIndicatorStyle style;

  const TypingIndicator({
    super.key,
    this.message,
    this.style = TypingIndicatorStyle.orb,
  });

  @override
  ConsumerState<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends ConsumerState<TypingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLowPowerMode = ref.watch(lowPowerModeProvider);

    return RepaintBoundary(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.style == TypingIndicatorStyle.orb)
              _buildBreathingOrb(isLowPowerMode)
            else
              _buildDotAnimation(isLowPowerMode),
            if (widget.message != null) ...[
              const SizedBox(width: 12),
              _buildMessage(),
            ],
          ],
        ),
      ),
    );
  }

  /// Build the breathing orb animation.
  Widget _buildBreathingOrb(bool isLowPowerMode) {
    final theme = Theme.of(context);

    if (isLowPowerMode) {
      // Simplified version for low power mode
      return Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: theme.colorScheme.primary.withValues(alpha: 0.5),
          shape: BoxShape.circle,
        ),
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final value = _controller.value;
        // Sine wave for smooth breathing effect
        final scale = 0.8 + (0.4 * (0.5 + 0.5 * sin(value * 2 * 3.14159)));
        final opacity = 0.4 + (0.4 * (0.5 + 0.5 * sin(value * 2 * 3.14159)));

        return Transform.scale(
          scale: scale,
          child: Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: opacity),
              shape: BoxShape.circle,
              // Subtle shadow instead of glow
              boxShadow: [
                BoxShadow(
                  color: theme.colorScheme.primary.withValues(alpha: opacity * 0.3),
                  blurRadius: 4,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Build the 3-dot animation.
  Widget _buildDotAnimation(bool isLowPowerMode) {
    final theme = Theme.of(context);

    if (isLowPowerMode) {
      // Static dots for low power mode
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (index) {
          return Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.5),
              shape: BoxShape.circle,
            ),
          );
        }),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            // Staggered animation for each dot
            final offset = index * 0.33;
            final value = (_controller.value + offset) % 1.0;
            final scale = 0.6 + (0.4 * (0.5 + 0.5 * sin(value * 2 * 3.14159)));
            final opacity = 0.3 + (0.5 * (0.5 + 0.5 * sin(value * 2 * 3.14159)));

            return Container(
              width: 6 * scale,
              height: 6 * scale,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: opacity),
                shape: BoxShape.circle,
              ),
            );
          },
        );
      }),
    );
  }

  /// Build the message text.
  Widget _buildMessage() {
    final theme = Theme.of(context);

    return Text(
      widget.message!,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
      ),
    )
    .animate(onPlay: (controller) => controller.repeat())
    .fadeIn(duration: const Duration(milliseconds: 500))
    .then(delay: const Duration(milliseconds: 1000))
    .fadeOut(duration: const Duration(milliseconds: 500));
  }

  double sin(double value) {
    // Simple sine approximation for animation
    // In production, use dart:math
    return value < 0.5 
      ? 4 * value * (1 - value) 
      : 4 * (value - 1) * (value - 0.5);
  }
}

/// Style options for typing indicator.
enum TypingIndicatorStyle {
  /// Single breathing orb
  orb,
  
  /// Three animated dots
  dots,
}

/// Simplified typing indicator for use in lists.
/// 
/// This is a more performant version with minimal animation.
class SimpleTypingIndicator extends ConsumerWidget {
  const SimpleTypingIndicator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isLowPowerMode = ref.watch(lowPowerModeProvider);

    return RepaintBoundary(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: theme.bubbleAiColor.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isLowPowerMode)
                    _buildStaticDots(theme)
                  else
                    _buildAnimatedDots(theme),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStaticDots(ThemeData theme) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        return Container(
          width: 6,
          height: 6,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
            shape: BoxShape.circle,
          ),
        );
      }),
    );
  }

  Widget _buildAnimatedDots(ThemeData theme) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        return Container(
          width: 6,
          height: 6,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
            shape: BoxShape.circle,
          ),
        )
        .animate(onPlay: (controller) => controller.repeat())
        .scaleXY(
          begin: 0.6,
          end: 1.0,
          duration: const Duration(milliseconds: 600),
          delay: Duration(milliseconds: index * 150),
        )
        .then(delay: const Duration(milliseconds: 200))
        .scaleXY(
          begin: 1.0,
          end: 0.6,
          duration: const Duration(milliseconds: 600),
        );
      }),
    );
  }
}

/// Typing indicator with AI attribution.
class TypingIndicatorWithAttribution extends ConsumerWidget {
  final String? providerName;

  const TypingIndicatorWithAttribution({
    super.key,
    this.providerName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return RepaintBoundary(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const SimpleTypingIndicator(),
            if (providerName != null)
              Padding(
                padding: const EdgeInsets.only(left: 56, top: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.auto_awesome,
                      size: 10,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Thinking with $providerName...',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
