/// Analytics Service for tracking user interactions and conversions.
/// 
/// This is a UI-only implementation. Replace with actual analytics
/// backend (Firebase Analytics, Mixpanel, Amplitude, etc.)
/// 
/// Reference: TASK 7 - Analytics & Instrumentation Hooks
class AnalyticsService {
  AnalyticsService._();

  static final AnalyticsService _instance = AnalyticsService._();
  static AnalyticsService get instance => _instance;

  bool _enabled = true;
  final List<AnalyticsEvent> _eventQueue = [];

  /// Enable/disable analytics.
  void setEnabled(bool enabled) {
    _enabled = enabled;
  }

  /// Log an analytics event.
  /// 
  /// [name] - Event name (use predefined constants)
  /// [parameters] - Event parameters
  void logEvent(String name, {Map<String, dynamic>? parameters}) {
    if (!_enabled) return;

    final event = AnalyticsEvent(
      name: name,
      parameters: parameters ?? {},
      timestamp: DateTime.now(),
    );

    _eventQueue.add(event);

    // TODO: Replace with actual analytics implementation
    // Example: FirebaseAnalytics.instance.logEvent(
    //   name: name,
    //   parameters: parameters,
    // );

    // For development, print to console
    _printEvent(event);
  }

  void _printEvent(AnalyticsEvent event) {
    final buffer = StringBuffer();
    buffer.writeln('╔═══════════════════════════════════════════');
    buffer.writeln('║ 📊 ANALYTICS EVENT');
    buffer.writeln('╠═══════════════════════════════════════════');
    buffer.writeln('║ Name: ${event.name}');
    buffer.writeln('║ Time: ${event.timestamp}');
    if (event.parameters.isNotEmpty) {
      buffer.writeln('║ Parameters:');
      event.parameters.forEach((key, value) {
        buffer.writeln('║   • $key: $value');
      });
    }
    buffer.writeln('╚═══════════════════════════════════════════');
    // ignore: avoid_print
    print(buffer.toString());
  }

  /// Get queued events (for batching).
  List<AnalyticsEvent> getQueuedEvents() {
    final events = List<AnalyticsEvent>.from(_eventQueue);
    _eventQueue.clear();
    return events;
  }

  // ============================================
  // PREMIUM EVENTS
  // ============================================

  /// Log when premium upsell is viewed.
  void logPremiumViewed({
    required String source,
    String? variant,
    String? trigger,
  }) {
    logEvent(AnalyticsEvents.premiumViewed, parameters: {
      'source': source,
      if (variant != null) 'variant': variant,
      if (trigger != null) 'trigger': trigger,
    });
  }

  /// Log when trial is started.
  void logTrialStarted({
    required String source,
    int? trialDurationDays,
  }) {
    logEvent(AnalyticsEvents.premiumTrialStarted, parameters: {
      'source': source,
      if (trialDurationDays != null) 'trial_duration_days': trialDurationDays,
    });
  }

  /// Log when purchase is attempted.
  void logPurchaseAttempt({
    required String productId,
    required String source,
  }) {
    logEvent(AnalyticsEvents.premiumPurchasedAttempt, parameters: {
      'product_id': productId,
      'source': source,
    });
  }

  /// Log when purchase is successful.
  void logPurchaseSuccess({
    required String productId,
    required String source,
    String? price,
    String? currency,
  }) {
    logEvent(AnalyticsEvents.premiumPurchasedSuccess, parameters: {
      'product_id': productId,
      'source': source,
      if (price != null) 'price': price,
      if (currency != null) 'currency': currency,
    });
  }

  /// Log when upsell CTA is clicked.
  void logUpsellClicked({
    required String component,
    required String location,
    String? variant,
  }) {
    logEvent(AnalyticsEvents.premiumUpsellClicked, parameters: {
      'component': component,
      'location': location,
      if (variant != null) 'variant': variant,
    });
  }

  /// Log when theme is changed.
  void logThemeChanged({
    required String themeName,
    required bool isPremium,
    bool? wasLocked,
  }) {
    logEvent(AnalyticsEvents.themeChanged, parameters: {
      'theme_name': themeName,
      'is_premium': isPremium,
      if (wasLocked != null) 'was_locked': wasLocked,
    });
  }

  /// Log when animation intensity is changed.
  void logAnimationIntensityChanged({
    required String intensity,
  }) {
    logEvent(AnalyticsEvents.animationIntensityChanged, parameters: {
      'intensity': intensity,
    });
  }

  /// Log when low power mode is toggled.
  void logLowPowerModeToggled({
    required bool enabled,
  }) {
    logEvent(AnalyticsEvents.lowPowerModeToggled, parameters: {
      'enabled': enabled,
    });
  }
}

/// Analytics event model.
class AnalyticsEvent {
  final String name;
  final Map<String, dynamic> parameters;
  final DateTime timestamp;

  const AnalyticsEvent({
    required this.name,
    required this.parameters,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'parameters': parameters,
    'timestamp': timestamp.toIso8601String(),
  };
}

/// Predefined analytics event names.
class AnalyticsEvents {
  AnalyticsEvents._();

  // Premium Events
  static const String premiumViewed = 'premium_viewed';
  static const String premiumTrialStarted = 'premium_trial_started';
  static const String premiumPurchasedAttempt = 'premium_purchased_attempt';
  static const String premiumPurchasedSuccess = 'premium_purchased_success';
  static const String premiumUpsellClicked = 'premium_upsell_clicked';
  static const String premiumDeactivated = 'premium_deactivated';
  static const String premiumTrialExpired = 'premium_trial_expired';

  // Theme Events
  static const String themeChanged = 'theme_changed';
  static const String animationIntensityChanged = 'animation_intensity_changed';
  static const String lowPowerModeToggled = 'low_power_mode_toggled';

  // Chat Events
  static const String messageSent = 'message_sent';
  static const String moodSelected = 'mood_selected';
  static const String settingsOpened = 'settings_opened';
}

/// Global analytics instance for easy access.
final analytics = AnalyticsService.instance;
