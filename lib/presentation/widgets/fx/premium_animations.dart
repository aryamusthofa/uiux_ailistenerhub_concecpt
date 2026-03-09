import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../providers/premium_provider.dart';

/// Premium animations collection with performance guard.
/// 
/// Features:
/// - Enhanced message appearance with layered parallax
/// - Subtle particle burst effects
/// - Performance guard (auto-disable on low power/battery saver)
/// - Fallback simpler animation for non-premium
/// 
/// Reference: TASK 3 - Premium Animations & Microinteractions
class PremiumAnimations {
  PremiumAnimations._();

  // ============================================
  // MESSAGE APPEARANCE ANIMATION
  // ============================================

  /// Enhanced message appearance with parallax and optional particles.
  /// 
  /// [isPremium] - Whether user has premium access
  /// [intensity] - Animation intensity level
  /// [isUser] - Whether this is a user message (affects direction)
  static Widget messageAppearance({
    required Widget child,
    required bool isPremium,
    required AnimationIntensity intensity,
    required bool isUser,
    Duration delay = Duration.zero,
  }) {
    // Non-premium: Simple fade + slide
    if (!isPremium || intensity == AnimationIntensity.minimal) {
      return _simpleMessageAppearance(
        child: child,
        isUser: isUser,
        delay: delay,
      );
    }

    // Premium: Enhanced with parallax
    return _enhancedMessageAppearance(
      child: child,
      intensity: intensity,
      isUser: isUser,
      delay: delay,
    );
  }

  /// Simple message appearance (non-premium fallback).
  static Widget _simpleMessageAppearance({
    required Widget child,
    required bool isUser,
    Duration delay = Duration.zero,
  }) {
    return child
      .animate(delay: delay)
      .fadeIn(duration: const Duration(milliseconds: 200))
      .slideX(
        begin: isUser ? 0.2 : -0.2,
        end: 0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
      );
  }

  /// Enhanced message appearance (premium).
  static Widget _enhancedMessageAppearance({
    required Widget child,
    required AnimationIntensity intensity,
    required bool isUser,
    Duration delay = Duration.zero,
  }) {
    final speedMultiplier = intensity.speedMultiplier;
    final showParticles = intensity.showParticles;

    return Stack(
      children: [
        // Optional particle burst
        if (showParticles)
          Positioned.fill(
            child: _ParticleBurst(
              isUser: isUser,
              delay: delay,
            ),
          ),
        
        // Main content with parallax
        child
          .animate(delay: delay)
          .fadeIn(
            duration: Duration(milliseconds: (250 * speedMultiplier).round()),
          )
          .slideX(
            begin: isUser ? 0.3 : -0.3,
            end: 0,
            duration: Duration(milliseconds: (350 * speedMultiplier).round()),
            curve: Curves.easeOutCubic,
          )
          .scaleXY(
            begin: 0.95,
            end: 1.0,
            duration: Duration(milliseconds: (300 * speedMultiplier).round()),
            curve: Curves.easeOutBack,
          ),
      ],
    );
  }

  // ============================================
  // PREMIUM BUTTON PRESS EFFECT
  // ============================================

  /// Premium button press with ripple and glow.
  static Widget buttonPressEffect({
    required Widget child,
    required bool isPremium,
    required AnimationIntensity intensity,
  }) {
    if (!isPremium || intensity == AnimationIntensity.minimal) {
      return child;
    }

    return child
      .animate(
        onPlay: (controller) => controller.repeat(reverse: true),
      )
      .shimmer(
        duration: const Duration(seconds: 2),
        color: Colors.white.withValues(alpha: 0.1),
      );
  }

  // ============================================
  // PREMIUM CARD HOVER/GLOW
  // ============================================

  /// Premium card with subtle glow effect.
  static Widget premiumCardGlow({
    required Widget child,
    required bool isPremium,
    required Color glowColor,
    AnimationIntensity intensity = AnimationIntensity.medium,
  }) {
    if (!isPremium || intensity == AnimationIntensity.minimal) {
      return child;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: glowColor.withValues(alpha: 0.2),
            blurRadius: intensity == AnimationIntensity.high ? 20 : 12,
            spreadRadius: intensity == AnimationIntensity.high ? 2 : 0,
          ),
        ],
      ),
      child: child,
    );
  }

  // ============================================
  // PREMIUM TYPING INDICATOR
  // ============================================

  /// Premium typing indicator with enhanced animation.
  static Widget premiumTypingIndicator({
    required bool isPremium,
    required AnimationIntensity intensity,
    Color? color,
  }) {
    if (!isPremium || intensity == AnimationIntensity.minimal) {
      return _SimpleTypingDots(color: color);
    }

    return _PremiumTypingOrb(
      intensity: intensity,
      color: color,
    );
  }
}

/// Particle burst effect for premium message appearance.
class _ParticleBurst extends StatefulWidget {
  final bool isUser;
  final Duration delay;

  const _ParticleBurst({
    required this.isUser,
    required this.delay,
  });

  @override
  State<_ParticleBurst> createState() => _ParticleBurstState();
}

class _ParticleBurstState extends State<_ParticleBurst>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<_Particle> _particles = [];
  final _random = math.Random();

  @override
  void initState() {
    super.initState();
    
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    // Generate particles
    for (int i = 0; i < 8; i++) {
      _particles.add(_Particle(
        angle: (i / 8) * 2 * math.pi + (_random.nextDouble() - 0.5) * 0.5,
        speed: 0.3 + _random.nextDouble() * 0.4,
        size: 3 + _random.nextDouble() * 4,
        delay: _random.nextDouble() * 0.2,
      ));
    }

    // Start animation after delay
    Future.delayed(widget.delay, () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final particleColors = theme.particleColors ?? [
      theme.colorScheme.primary,
      theme.colorScheme.secondary,
    ];

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Stack(
          children: _particles.asMap().entries.map((entry) {
            final index = entry.key;
            final particle = entry.value;
            
            // Apply particle delay
            final adjustedProgress = math.max(
              0.0,
              (_controller.value - particle.delay) / (1 - particle.delay),
            );
            
            if (adjustedProgress <= 0) return const SizedBox.shrink();

            final distance = adjustedProgress * 60 * particle.speed;
            final x = math.cos(particle.angle) * distance;
            final y = math.sin(particle.angle) * distance;
            final opacity = (1 - adjustedProgress) * 0.6;

            return Positioned(
              left: widget.isUser ? null : 20 + x,
              right: widget.isUser ? 20 - x : null,
              top: 20 + y,
              child: Opacity(
                opacity: opacity,
                child: Container(
                  width: particle.size,
                  height: particle.size,
                  decoration: BoxDecoration(
                    color: particleColors[index % particleColors.length],
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _Particle {
  final double angle;
  final double speed;
  final double size;
  final double delay;

  _Particle({
    required this.angle,
    required this.speed,
    required this.size,
    required this.delay,
  });
}

/// Simple typing dots (non-premium).
class _SimpleTypingDots extends StatelessWidget {
  final Color? color;

  const _SimpleTypingDots({this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dotColor = color ?? theme.colorScheme.primary;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        return Container(
          width: 6,
          height: 6,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: dotColor.withValues(alpha: 0.4),
            shape: BoxShape.circle,
          ),
        )
        .animate(onPlay: (controller) => controller.repeat())
        .scaleXY(
          begin: 0.6,
          end: 1.0,
          duration: const Duration(milliseconds: 600),
          delay: Duration(milliseconds: index * 150),
        );
      }),
    );
  }
}

/// Premium typing orb (premium).
class _PremiumTypingOrb extends StatefulWidget {
  final AnimationIntensity intensity;
  final Color? color;

  const _PremiumTypingOrb({
    required this.intensity,
    this.color,
  });

  @override
  State<_PremiumTypingOrb> createState() => _PremiumTypingOrbState();
}

class _PremiumTypingOrbState extends State<_PremiumTypingOrb>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(
        milliseconds: widget.intensity == AnimationIntensity.high ? 1200 : 1500,
      ),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final orbColor = widget.color ?? theme.colorScheme.primary;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final value = _controller.value;
        final scale = 0.7 + (0.3 * math.sin(value * 2 * math.pi));
        final opacity = 0.4 + (0.4 * math.sin(value * 2 * math.pi));

        return Transform.scale(
          scale: scale,
          child: Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: orbColor.withValues(alpha: opacity),
              shape: BoxShape.circle,
              boxShadow: widget.intensity == AnimationIntensity.high
                ? [
                    BoxShadow(
                      color: orbColor.withValues(alpha: opacity * 0.5),
                      blurRadius: 12,
                      spreadRadius: 2,
                    ),
                  ]
                : null,
            ),
          ),
        );
      },
    );
  }
}

/// Premium shimmer effect for locked content.
class PremiumShimmer extends ConsumerWidget {
  final Widget child;
  final bool isLocked;

  const PremiumShimmer({
    super.key,
    required this.child,
    required this.isLocked,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPremium = ref.watch(isPremiumProvider);
    
    if (!isLocked || isPremium) {
      return child;
    }

    return child
      .animate(onPlay: (controller) => controller.repeat())
      .shimmer(
        duration: const Duration(seconds: 2),
        color: Colors.white.withValues(alpha: 0.1),
      );
  }
}

/// Premium glow container for premium content.
class PremiumGlowContainer extends ConsumerWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadius? borderRadius;

  const PremiumGlowContainer({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isPremium = ref.watch(isPremiumProvider);
    final intensity = ref.watch(animationIntensityProvider);
    final glowColor = theme.glowColor ?? theme.colorScheme.primary;

    if (!isPremium || intensity == AnimationIntensity.minimal) {
      return Container(
        padding: padding,
        margin: margin,
        decoration: BoxDecoration(
          borderRadius: borderRadius ?? BorderRadius.circular(16),
        ),
        child: child,
      );
    }

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: borderRadius ?? BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: glowColor.withValues(
              alpha: intensity == AnimationIntensity.high ? 0.25 : 0.15,
            ),
            blurRadius: intensity == AnimationIntensity.high ? 24 : 16,
            spreadRadius: intensity == AnimationIntensity.high ? 2 : 0,
          ),
        ],
      ),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: borderRadius ?? BorderRadius.circular(16),
          color: theme.colorScheme.surface.withValues(alpha: 0.8),
        ),
        child: child,
      ),
    );
  }
}

/// Widget that conditionally applies premium animations.
class PremiumAnimatedBuilder extends ConsumerWidget {
  final Widget child;
  final Widget Function(BuildContext, Widget, bool isPremium) builder;

  const PremiumAnimatedBuilder({
    super.key,
    required this.child,
    required this.builder,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPremium = ref.watch(isPremiumProvider);
    return builder(context, child, isPremium);
  }
}
