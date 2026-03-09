import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Utility class for device-related operations.
/// 
/// Provides performance detection and haptic feedback utilities.
/// Used to adapt UI based on device capabilities.
/// 
/// Reference: 01_STEP_FOUNDATION_V2.md - Device Performance utility
class DeviceUtils {
  DeviceUtils._(); // Private constructor to prevent instantiation

  /// Check if the device is likely a low-end/mid-tier device.
  /// 
  /// This is a heuristic based on available memory and platform.
  /// Used to disable heavy animations on weaker devices.
  static Future<bool> isLowPerformanceDevice() async {
    // On web, we can't easily detect performance
    if (kIsWeb) return false;

    try {
      // Check if running on an emulator (typically lower performance)
      if (Platform.isAndroid) {
        // Simple heuristic: check if it's likely an older device
        // In production, you might want to use device_info_plus
        return false; // Default to false for broader compatibility
      }
      return false;
    } catch (e) {
      // If we can't determine, assume mid-tier (don't disable features)
      return false;
    }
  }

  /// Check if battery saver mode is enabled.
  /// 
  /// Returns true if the device is in low power mode.
  /// When true, animations should be reduced or disabled.
  static Future<bool> isBatterySaverEnabled() async {
    // This would require battery_info package in production
    // For now, return false as default
    return false;
  }

  /// Trigger light haptic feedback.
  /// 
  /// Used for micro-interactions like button presses.
  static void lightHaptic() {
    if (!kIsWeb) {
      HapticFeedback.lightImpact();
    }
  }

  /// Trigger medium haptic feedback.
  /// 
  /// Used for more significant interactions like selection.
  static void mediumHaptic() {
    if (!kIsWeb) {
      HapticFeedback.mediumImpact();
    }
  }

  /// Trigger heavy haptic feedback.
  /// 
  /// Used for important actions like successful operations.
  static void heavyHaptic() {
    if (!kIsWeb) {
      HapticFeedback.heavyImpact();
    }
  }

  /// Trigger selection haptic feedback.
  /// 
  /// Used for scroll selection or picker changes.
  static void selectionHaptic() {
    if (!kIsWeb) {
      HapticFeedback.selectionClick();
    }
  }

  /// Get the appropriate animation duration based on device performance.
  /// 
  /// Returns shorter durations for low-performance devices.
  static Duration getAnimationDuration({
    Duration normal = const Duration(milliseconds: 300),
    Duration reduced = const Duration(milliseconds: 150),
  }) {
    // In production, this would check device performance
    // For now, return normal duration
    return normal;
  }

  /// Check if the current platform supports haptic feedback.
  static bool get supportsHaptic => !kIsWeb;

  /// Get screen width category.
  static ScreenSizeCategory getScreenCategory(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 360) return ScreenSizeCategory.small;
    if (width < 600) return ScreenSizeCategory.medium;
    if (width < 900) return ScreenSizeCategory.large;
    return ScreenSizeCategory.extraLarge;
  }
}

/// Screen size categories for responsive design.
enum ScreenSizeCategory {
  small,      // < 360dp (small phones)
  medium,     // 360-600dp (standard phones)
  large,      // 600-900dp (large phones/small tablets)
  extraLarge, // > 900dp (tablets)
}

/// Extension for ScreenSizeCategory.
extension ScreenSizeCategoryExtension on ScreenSizeCategory {
  bool get isSmall => this == ScreenSizeCategory.small;
  bool get isMedium => this == ScreenSizeCategory.medium;
  bool get isLarge => this == ScreenSizeCategory.large;
  bool get isExtraLarge => this == ScreenSizeCategory.extraLarge;
  
  /// Get the appropriate padding for this screen size.
  double get horizontalPadding {
    switch (this) {
      case ScreenSizeCategory.small:
        return 12.0;
      case ScreenSizeCategory.medium:
        return 16.0;
      case ScreenSizeCategory.large:
        return 24.0;
      case ScreenSizeCategory.extraLarge:
        return 32.0;
    }
  }
}
