import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/config/products.dart';
import 'theme_provider.dart';

/// Provider for premium status state.
/// 
/// Use this to watch premium status and manage premium features.
/// 
/// Reference: TASK 1 - Feature Flag & Provider
final premiumProvider = StateNotifierProvider<PremiumNotifier, PremiumState>(
  (ref) {
    final prefs = ref.watch(sharedPreferencesProvider);
    return PremiumNotifier(prefs);
  },
);

/// Provider to check if user is premium (convenience).
final isPremiumProvider = Provider<bool>((ref) {
  return ref.watch(premiumProvider).isPremium;
});

/// Provider to check if user is in trial period.
final isTrialActiveProvider = Provider<bool>((ref) {
  return ref.watch(premiumProvider).isTrialActive;
});

/// Provider to get days remaining in trial.
final trialDaysRemainingProvider = Provider<int?>((ref) {
  return ref.watch(premiumProvider).trialDaysRemaining;
});

/// Provider to get premium status text for UI.
final premiumStatusTextProvider = Provider<String>((ref) {
  final state = ref.watch(premiumProvider);
  if (state.isPremium) {
    return 'Premium Active';
  } else if (state.isTrialActive) {
    final days = state.trialDaysRemaining;
    return days != null ? '$days days left in trial' : 'Trial Active';
  }
  return 'Free Plan';
});

/// Provider to check if user can start trial.
final canStartTrialProvider = Provider<bool>((ref) {
  return ref.watch(premiumProvider).canStartTrial;
});

/// Provider to get session count.
final sessionCountProvider = Provider<int>((ref) {
  return ref.watch(premiumProvider).sessionCount;
});

/// Premium state class.
/// 
/// Contains all premium-related state that should persist across sessions.
class PremiumState {
  final bool isPremium;
  final DateTime? activeTrialEndsAt;
  final DateTime? trialStartedAt;
  final bool trialUsed;
  final DateTime? premiumExpiresAt;
  final String? activeProductId;
  final DateTime? lastUpsellShownAt;
  final int upsellShownCount;
  final int sessionCount;

  const PremiumState({
    this.isPremium = false,
    this.activeTrialEndsAt,
    this.trialStartedAt,
    this.trialUsed = false,
    this.premiumExpiresAt,
    this.activeProductId,
    this.lastUpsellShownAt,
    this.upsellShownCount = 0,
    this.sessionCount = 0,
  });

  /// Check if trial is currently active.
  bool get isTrialActive {
    if (activeTrialEndsAt == null) return false;
    return DateTime.now().isBefore(activeTrialEndsAt!);
  }

  /// Get days remaining in trial.
  int? get trialDaysRemaining {
    if (!isTrialActive) return null;
    final diff = activeTrialEndsAt!.difference(DateTime.now());
    return diff.inDays + 1; // Round up
  }

  /// Check if user can start a trial.
  /// 
  /// Returns false if:
  /// - User has already used trial
  /// - User is currently in trial
  /// - User is already premium
  bool get canStartTrial {
    if (isPremium) return false;
    if (isTrialActive) return false;
    if (trialUsed) return false;
    return true;
  }

  /// Check if premium has access to a specific feature.
  bool hasAccess(PremiumFeatureType feature) {
    return isPremium || isTrialActive;
  }

  /// Check if user should see assertive upsell (after 2 sessions).
  bool get shouldShowAssertiveUpsell {
    if (isPremium || isTrialActive) return false;
    return sessionCount >= 2;
  }

  /// Check if upsell should be shown (throttling).
  bool shouldShowUpsell({
    Duration minInterval = const Duration(hours: 4),
    int maxDailyShows = 3,
  }) {
    if (isPremium || isTrialActive) return false;
    
    // Check if enough time has passed since last upsell
    if (lastUpsellShownAt != null) {
      final timeSinceLast = DateTime.now().difference(lastUpsellShownAt!);
      if (timeSinceLast < minInterval) return false;
    }
    
    // Check daily limit
    if (upsellShownCount >= maxDailyShows) return false;
    
    return true;
  }

  PremiumState copyWith({
    bool? isPremium,
    DateTime? activeTrialEndsAt,
    DateTime? trialStartedAt,
    bool? trialUsed,
    DateTime? premiumExpiresAt,
    String? activeProductId,
    DateTime? lastUpsellShownAt,
    int? upsellShownCount,
    int? sessionCount,
    bool clearTrial = false,
    bool clearPremium = false,
  }) {
    return PremiumState(
      isPremium: isPremium ?? this.isPremium,
      activeTrialEndsAt: clearTrial 
        ? null 
        : (activeTrialEndsAt ?? this.activeTrialEndsAt),
      trialStartedAt: clearTrial 
        ? null 
        : (trialStartedAt ?? this.trialStartedAt),
      trialUsed: trialUsed ?? this.trialUsed,
      premiumExpiresAt: clearPremium 
        ? null 
        : (premiumExpiresAt ?? this.premiumExpiresAt),
      activeProductId: clearPremium 
        ? null 
        : (activeProductId ?? this.activeProductId),
      lastUpsellShownAt: lastUpsellShownAt ?? this.lastUpsellShownAt,
      upsellShownCount: upsellShownCount ?? this.upsellShownCount,
      sessionCount: sessionCount ?? this.sessionCount,
    );
  }

  @override
  String toString() {
    return 'PremiumState(isPremium: $isPremium, isTrialActive: $isTrialActive, '
        'trialDaysRemaining: $trialDaysRemaining)';
  }
}

/// Premium feature types for granular access control.
enum PremiumFeatureType {
  premiumThemes,
  premiumAnimations,
  advancedAurora,
  aiPersonality,
  cloudBackup,
  adFree,
}

/// Premium notifier that manages premium state.
/// 
/// Handles:
/// - Premium status tracking
/// - Trial management
/// - Persistence to SharedPreferences
/// - Analytics event logging
class PremiumNotifier extends StateNotifier<PremiumState> {
  final SharedPreferences _prefs;
  
  // Storage keys
  static const String _isPremiumKey = 'premium_is_active';
  static const String _trialEndsAtKey = 'premium_trial_ends_at';
  static const String _trialStartedAtKey = 'premium_trial_started_at';
  static const String _trialUsedKey = 'premium_trial_used';
  static const String _premiumExpiresAtKey = 'premium_expires_at';
  static const String _activeProductIdKey = 'premium_active_product_id';
  static const String _lastUpsellShownKey = 'premium_last_upsell_shown';
  static const String _upsellCountKey = 'premium_upsell_count';
  static const String _sessionCountKey = 'premium_session_count';

  PremiumNotifier(this._prefs) : super(const PremiumState()) {
    _loadSavedState();
  }

  /// Load saved premium state from SharedPreferences.
  void _loadSavedState() {
    final isPremium = _prefs.getBool(_isPremiumKey) ?? false;
    final trialEndsAt = _prefs.getString(_trialEndsAtKey);
    final trialStartedAt = _prefs.getString(_trialStartedAtKey);
    final trialUsed = _prefs.getBool(_trialUsedKey) ?? false;
    final premiumExpiresAt = _prefs.getString(_premiumExpiresAtKey);
    final activeProductId = _prefs.getString(_activeProductIdKey);
    final lastUpsellShown = _prefs.getString(_lastUpsellShownKey);
    final upsellCount = _prefs.getInt(_upsellCountKey) ?? 0;
    final sessionCount = _prefs.getInt(_sessionCountKey) ?? 0;

    state = PremiumState(
      isPremium: isPremium,
      activeTrialEndsAt: trialEndsAt != null 
        ? DateTime.parse(trialEndsAt) 
        : null,
      trialStartedAt: trialStartedAt != null 
        ? DateTime.parse(trialStartedAt) 
        : null,
      trialUsed: trialUsed,
      premiumExpiresAt: premiumExpiresAt != null 
        ? DateTime.parse(premiumExpiresAt) 
        : null,
      activeProductId: activeProductId,
      lastUpsellShownAt: lastUpsellShown != null 
        ? DateTime.parse(lastUpsellShown) 
        : null,
      upsellShownCount: upsellCount,
      sessionCount: sessionCount,
    );
  }

  // ============================================
  // PREMIUM ACTIVATION
  // ============================================

  /// Activate premium status.
  /// 
  /// Call this after successful purchase verification.
  /// 
  /// [productId] - The product ID that was purchased
  /// [expiresAt] - For subscriptions, when the subscription expires
  Future<void> activatePremium({
    required String productId,
    DateTime? expiresAt,
  }) async {
    await _prefs.setBool(_isPremiumKey, true);
    await _prefs.setString(_activeProductIdKey, productId);
    
    if (expiresAt != null) {
      await _prefs.setString(_premiumExpiresAtKey, expiresAt.toIso8601String());
    }

    state = state.copyWith(
      isPremium: true,
      activeProductId: productId,
      premiumExpiresAt: expiresAt,
      clearTrial: true, // Clear trial when premium activates
    );

    // Log analytics event
    _logAnalyticsEvent('premium_activated', {
      'product_id': productId,
      'has_expiry': expiresAt != null,
    });
  }

  /// Deactivate premium status.
  /// 
  /// Call this when subscription expires or is cancelled.
  Future<void> deactivatePremium() async {
    await _prefs.setBool(_isPremiumKey, false);
    await _prefs.remove(_activeProductIdKey);
    await _prefs.remove(_premiumExpiresAtKey);

    state = state.copyWith(
      isPremium: false,
      clearPremium: true,
    );

    _logAnalyticsEvent('premium_deactivated', {});
  }

  // ============================================
  // TRIAL MANAGEMENT
  // ============================================

  /// Start a free trial.
  /// 
  /// [duration] - Trial duration (default: 7 days)
  /// 
  /// Throws [TrialNotAvailableException] if trial cannot be started.
  Future<void> startTrial({Duration? duration}) async {
    // Safety check: cannot restart trial
    if (!state.canStartTrial) {
      throw TrialNotAvailableException(
        'Trial not available. Already used or currently active.'
      );
    }
    
    final trialDuration = duration ?? ProductConfig.trialDuration;
    final now = DateTime.now();
    final trialEndsAt = now.add(trialDuration);
    
    await _prefs.setString(_trialEndsAtKey, trialEndsAt.toIso8601String());
    await _prefs.setString(_trialStartedAtKey, now.toIso8601String());
    await _prefs.setBool(_trialUsedKey, true);

    state = state.copyWith(
      activeTrialEndsAt: trialEndsAt,
      trialStartedAt: now,
      trialUsed: true,
    );

    _logAnalyticsEvent('premium_trial_started', {
      'trial_duration_days': trialDuration.inDays,
      'trial_ends_at': trialEndsAt.toIso8601String(),
    });
  }

  /// End trial early (e.g., if user purchases during trial).
  Future<void> endTrial() async {
    await _prefs.remove(_trialEndsAtKey);
    
    state = state.copyWith(
      clearTrial: true,
    );
  }

  // ============================================
  // UPSELL TRACKING
  // ============================================

  /// Record that an upsell was shown.
  Future<void> recordUpsellShown() async {
    final now = DateTime.now();
    final newCount = state.upsellShownCount + 1;
    
    await _prefs.setString(_lastUpsellShownKey, now.toIso8601String());
    await _prefs.setInt(_upsellCountKey, newCount);

    state = state.copyWith(
      lastUpsellShownAt: now,
      upsellShownCount: newCount,
    );
  }

  /// Reset upsell counters (e.g., at midnight).
  Future<void> resetUpsellCounters() async {
    await _prefs.setInt(_upsellCountKey, 0);
    
    state = state.copyWith(
      upsellShownCount: 0,
    );
  }

  /// Increment session count (call on app start).
  Future<void> incrementSessionCount() async {
    final newCount = state.sessionCount + 1;
    await _prefs.setInt(_sessionCountKey, newCount);
    
    state = state.copyWith(
      sessionCount: newCount,
    );
  }

  // ============================================
  // ANALYTICS
  // ============================================

  void _logAnalyticsEvent(String eventName, Map<String, dynamic> parameters) {
    // TODO: Replace with actual analytics implementation
    // Example: FirebaseAnalytics.instance.logEvent(...)
    debugPrint('[Analytics] $eventName: $parameters');
  }

  // ============================================
  // VALIDATION
  // ============================================

  /// Check and update premium status (call periodically).
  /// 
  /// Returns true if status changed.
  Future<bool> validatePremiumStatus() async {
    final now = DateTime.now();
    bool statusChanged = false;

    // Check if trial expired
    if (state.isTrialActive && 
        state.activeTrialEndsAt != null &&
        now.isAfter(state.activeTrialEndsAt!)) {
      await endTrial();
      statusChanged = true;
      
      _logAnalyticsEvent('premium_trial_expired', {});
    }

    // Check if subscription expired
    if (state.isPremium && 
        state.premiumExpiresAt != null &&
        now.isAfter(state.premiumExpiresAt!)) {
      await deactivatePremium();
      statusChanged = true;
    }

    return statusChanged;
  }
}

/// Provider for upsell variant (A/B testing support).
/// 
/// Use this to control which upsell variant is shown.
final upsellVariantProvider = StateProvider<UpsellVariant>(
  (ref) => UpsellVariant.medium,
);

/// Upsell variants for A/B testing.
enum UpsellVariant {
  /// Subtle: Only show lock icon in theme picker
  subtle,
  
  /// Medium: Persistent banner + CTA after 5 messages
  medium,
  
  /// Assertive: Trial modal after 2 sessions
  assertive,
}

/// Extension for UpsellVariant.
extension UpsellVariantExtension on UpsellVariant {
  String get displayName {
    switch (this) {
      case UpsellVariant.subtle:
        return 'Subtle';
      case UpsellVariant.medium:
        return 'Medium';
      case UpsellVariant.assertive:
        return 'Assertive';
    }
  }
}

/// Provider for animation intensity setting.
/// 
/// Controls the intensity of premium animations.
final animationIntensityProvider = StateProvider<AnimationIntensity>(
  (ref) => AnimationIntensity.medium,
);

/// Animation intensity levels.
enum AnimationIntensity {
  /// Minimal animations (battery saver)
  minimal,
  
  /// Balanced animations
  medium,
  
  /// Full premium animations
  high,
}

/// Extension for AnimationIntensity.
extension AnimationIntensityExtension on AnimationIntensity {
  String get displayName {
    switch (this) {
      case AnimationIntensity.minimal:
        return 'Minimal';
      case AnimationIntensity.medium:
        return 'Balanced';
      case AnimationIntensity.high:
        return 'Premium';
    }
  }
  
  /// Get the animation speed multiplier.
  double get speedMultiplier {
    switch (this) {
      case AnimationIntensity.minimal:
        return 0.5;
      case AnimationIntensity.medium:
        return 1.0;
      case AnimationIntensity.high:
        return 1.5;
    }
  }
  
  /// Check if particle effects should be shown.
  bool get showParticles => this == AnimationIntensity.high;
  
  /// Check if parallax effects should be shown.
  bool get showParallax => this != AnimationIntensity.minimal;
}

/// Exception thrown when trial cannot be started.
class TrialNotAvailableException implements Exception {
  final String message;
  
  const TrialNotAvailableException(this.message);
  
  @override
  String toString() => 'TrialNotAvailableException: $message';
}
