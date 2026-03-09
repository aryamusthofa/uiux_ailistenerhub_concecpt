import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../providers/theme_provider.dart';

/// Aurora background widget with event-driven animation.
/// 
/// Design Philosophy:
/// - Static gradient by default (GPU-efficient)
/// - Short/soft animation only on specified events (mood change, AI response)
/// - Runtime intensity control (low/medium/high)
/// - Performance guard for battery saver mode
/// 
/// Performance Features:
/// - Uses AnimatedContainer instead of continuous CustomPainter
/// - No shader usage (GPU-efficient)
/// - Respects low power mode
/// - Minimal repaint cost through proper widget structure
/// 
/// Reference: TASK B - Background / Aurora System
class AuroraBackground extends ConsumerStatefulWidget {
  /// The child widget to display on top of the aurora.
  final Widget child;

  /// Whether to enable animation on mood changes.
  final bool animateOnMoodChange;

  /// Base intensity of the aurora effect.
  final AuroraIntensity intensity;

  const AuroraBackground({
    super.key,
    required this.child,
    this.animateOnMoodChange = true,
    this.intensity = AuroraIntensity.medium,
  });

  @override
  ConsumerState<AuroraBackground> createState() => _AuroraBackgroundState();
}

class _AuroraBackgroundState extends ConsumerState<AuroraBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;
  
  // Track previous mood color to detect changes
  Color? _previousMoodColor;
  
  // Current gradient colors
  List<Color> _currentColors = [];

  @override
  void initState() {
    super.initState();
    
    // Initialize animation controller for event-driven animations
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOutCubic,
    );
    
    // Initialize with default colors
    _currentColors = _getDefaultColors();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Watch theme state for changes
    final themeState = ref.watch(themeProvider);
    final themeData = ref.watch(themeDataProvider);
    final isLowPowerMode = themeState.isLowPowerMode;
    
    // Get mood color if available
    final moodColor = themeState.currentMood?.primaryColor;
    
    // Detect mood change and trigger animation
    if (moodColor != _previousMoodColor && widget.animateOnMoodChange) {
      _previousMoodColor = moodColor;
      if (!isLowPowerMode) {
        _triggerMoodAnimation(moodColor, themeData);
      }
    }

    // Get effective colors based on state
    final colors = _getEffectiveColors(
      moodColor: moodColor,
      themeData: themeData,
      isLowPowerMode: isLowPowerMode,
    );

    // Get effective intensity
    final effectiveIntensity = _getEffectiveIntensity(isLowPowerMode);

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: _interpolateColors(colors, effectiveIntensity),
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }

  /// Get default gradient colors.
  List<Color> _getDefaultColors() {
    return const [
      Color(0xFFE8F5E9), // Very light green
      Color(0xFFF1F8E9), // Light sage
      Color(0xFFF5F5F5), // Neutral
    ];
  }

  /// Get effective colors based on current state.
  List<Color> _getEffectiveColors({
    Color? moodColor,
    required ThemeData themeData,
    required bool isLowPowerMode,
  }) {
    // If low power mode, use simpler colors
    if (isLowPowerMode) {
      return [
        themeData.colorScheme.background,
        themeData.colorScheme.background.withValues(alpha: 0.95),
        themeData.colorScheme.surface,
      ];
    }

    // If mood color is set, blend it with theme colors
    if (moodColor != null) {
      return [
        _blendColor(moodColor, 0.3),
        _blendColor(moodColor, 0.15),
        themeData.colorScheme.background,
      ];
    }

    // Use theme's aurora colors
    return themeData.auroraColors;
  }

  /// Blend a color with white/dark based on intensity.
  Color _blendColor(Color color, double factor) {
    return Color.lerp(
      color,
      color.computeLuminance() > 0.5 ? Colors.white : Colors.black,
      factor,
    )!;
  }

  /// Get effective intensity based on power mode.
  double _getEffectiveIntensity(bool isLowPowerMode) {
    if (isLowPowerMode) return 0.3;
    
    switch (widget.intensity) {
      case AuroraIntensity.low:
        return 0.5;
      case AuroraIntensity.medium:
        return 0.75;
      case AuroraIntensity.high:
        return 1.0;
    }
  }

  /// Interpolate colors based on animation value.
  List<Color> _interpolateColors(List<Color> targetColors, double intensity) {
    if (_currentColors.length != targetColors.length) {
      _currentColors = targetColors;
      return targetColors;
    }

    final animationValue = _animation.value;
    
    return List.generate(targetColors.length, (index) {
      final target = targetColors[index];
      final current = _currentColors[index];
      
      // Blend based on animation progress
      final blended = Color.lerp(current, target, animationValue) ?? target;
      
      // Apply intensity
      return Color.lerp(
        blended,
        blended.withValues(alpha: 0.5),
        1.0 - intensity,
      ) ?? blended;
    });
  }

  /// Trigger animation when mood changes.
  void _triggerMoodAnimation(Color? moodColor, ThemeData themeData) {
    // Update current colors before animation
    _currentColors = _getEffectiveColors(
      moodColor: moodColor,
      themeData: themeData,
      isLowPowerMode: false,
    );
    
    // Reset and start animation
    _animationController
      ..reset()
      ..forward();
  }
}

/// Aurora intensity levels.
enum AuroraIntensity {
  /// Low intensity - minimal color variation, best for battery
  low,
  
  /// Medium intensity - balanced visuals and performance
  medium,
  
  /// High intensity - full visual effects
  high,
}

/// Extension for AuroraIntensity.
extension AuroraIntensityExtension on AuroraIntensity {
  String get label {
    switch (this) {
      case AuroraIntensity.low:
        return 'Low (Battery Saver)';
      case AuroraIntensity.medium:
        return 'Medium (Balanced)';
      case AuroraIntensity.high:
        return 'High (Premium Visuals)';
    }
  }
}

/// Static aurora background for maximum performance.
/// 
/// Use this variant when:
/// - Device is in battery saver mode
/// - User prefers minimal animations
/// - Maximum scroll performance is needed
class StaticAuroraBackground extends ConsumerWidget {
  final Widget child;

  const StaticAuroraBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeData = ref.watch(themeDataProvider);
    final moodColor = ref.watch(moodColorProvider);

    final colors = _getStaticColors(
      moodColor: moodColor,
      themeData: themeData,
    );

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
      child: child,
    );
  }

  List<Color> _getStaticColors({
    Color? moodColor,
    required ThemeData themeData,
  }) {
    if (moodColor != null) {
      return [
        moodColor.withValues(alpha: 0.2),
        themeData.colorScheme.background,
        themeData.colorScheme.surface.withValues(alpha: 0.5),
      ];
    }

    return themeData.auroraColors;
  }
}

/// Performance-optimized aurora that switches between animated and static
/// based on device capabilities and scroll state.
class AdaptiveAuroraBackground extends ConsumerStatefulWidget {
  final Widget child;
  final ScrollController? scrollController;

  const AdaptiveAuroraBackground({
    super.key,
    required this.child,
    this.scrollController,
  });

  @override
  ConsumerState<AdaptiveAuroraBackground> createState() => 
    _AdaptiveAuroraBackgroundState();
}

class _AdaptiveAuroraBackgroundState 
    extends ConsumerState<AdaptiveAuroraBackground> {
  bool _isScrolling = false;

  @override
  void initState() {
    super.initState();
    widget.scrollController?.addListener(_onScroll);
  }

  @override
  void dispose() {
    widget.scrollController?.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    if (!_isScrolling) {
      setState(() => _isScrolling = true);
    }
    
    // Debounce scroll end
    Future.delayed(const Duration(milliseconds: 150), () {
      if (mounted) {
        setState(() => _isScrolling = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isLowPowerMode = ref.watch(lowPowerModeProvider);
    
    // Use static background when scrolling or in low power mode
    if (_isScrolling || isLowPowerMode) {
      return StaticAuroraBackground(child: widget.child);
    }

    return AuroraBackground(child: widget.child);
  }
}
