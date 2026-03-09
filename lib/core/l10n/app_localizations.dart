import 'dart:async';

import 'package:flutter/material.dart';

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

/// App Localizations
/// 
/// Provides localized strings for the app.
/// 
/// Reference: Deliverable E - Global & Store Readiness
/// 
/// To add a new locale:
/// 1. Create app_localizations_[locale].dart
/// 2. Add to _localizedValues map below
/// 3. Update supportedLocales
class AppLocalizations {
  final Locale locale;
  
  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = 
    _AppLocalizationsDelegate();

  static const List<Locale> supportedLocales = [
    Locale('en'), // English
    Locale('id'), // Indonesian
  ];

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': AppLocalizationsEn.values,
    'id': AppLocalizationsId.values,
  };

  String _get(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? key;
  }

  // ============================================
  // GENERAL
  // ============================================
  
  String get appName => _get('appName');
  String get appTagline => _get('appTagline');
  
  // ============================================
  // NAVIGATION
  // ============================================
  
  String get home => _get('home');
  String get chat => _get('chat');
  String get settings => _get('settings');
  
  // ============================================
  // HOME SCREEN
  // ============================================
  
  String get greetingMorning => _get('greetingMorning');
  String get greetingAfternoon => _get('greetingAfternoon');
  String get greetingEvening => _get('greetingEvening');
  String get howAreYouFeeling => _get('howAreYouFeeling');
  String get feelingStatus => _get('feelingStatus');
  String get selectYourMood => _get('selectYourMood');
  String get startChatting => _get('startChatting');
  
  // ============================================
  // CHAT SCREEN
  // ============================================
  
  String get aiListener => _get('aiListener');
  String get alwaysHereToListen => _get('alwaysHereToListen');
  String get typeAMessage => _get('typeAMessage');
  String get thinkingWith => _get('thinkingWith');
  
  // ============================================
  // MOODS
  // ============================================
  
  String get moodCalm => _get('moodCalm');
  String get moodHappy => _get('moodHappy');
  String get moodSad => _get('moodSad');
  String get moodAnxious => _get('moodAnxious');
  String get moodAngry => _get('moodAngry');
  String get moodTired => _get('moodTired');
  String get moodExcited => _get('moodExcited');
  String get moodConfused => _get('moodConfused');
  
  // ============================================
  // PREMIUM
  // ============================================
  
  String get premium => _get('premium');
  String get unlockPremium => _get('unlockPremium');
  String get premiumActive => _get('premiumActive');
  String get freePlan => _get('freePlan');
  String get trialActive => _get('trialActive');
  String get daysLeftInTrial => _get('daysLeftInTrial');
  String get startFreeTrial => _get('startFreeTrial');
  String get trialDaysFree => _get('trialDaysFree');
  String get tryPremiumFree => _get('tryPremiumFree');
  String get premiumSubtitle => _get('premiumSubtitle');
  String get continueButton => _get('continueButton');
  String get maybeLater => _get('maybeLater');
  String get cancelAnytime => _get('cancelAnytime');
  String get termsApply => _get('termsApply');
  String get subscriptionRenews => _get('subscriptionRenews');
  
  // ============================================
  // PREMIUM FEATURES
  // ============================================
  
  String get featureExclusiveThemes => _get('featureExclusiveThemes');
  String get featureExclusiveThemesDesc => _get('featureExclusiveThemesDesc');
  String get featurePremiumAnimations => _get('featurePremiumAnimations');
  String get featurePremiumAnimationsDesc => _get('featurePremiumAnimationsDesc');
  String get featureAdvancedAurora => _get('featureAdvancedAurora');
  String get featureAdvancedAuroraDesc => _get('featureAdvancedAuroraDesc');
  String get featureAiPersonality => _get('featureAiPersonality');
  String get featureAiPersonalityDesc => _get('featureAiPersonalityDesc');
  String get featureCloudBackup => _get('featureCloudBackup');
  String get featureCloudBackupDesc => _get('featureCloudBackupDesc');
  String get featureAdFree => _get('featureAdFree');
  String get featureAdFreeDesc => _get('featureAdFreeDesc');
  
  // ============================================
  // PRICING
  // ============================================
  
  String get monthly => _get('monthly');
  String get yearly => _get('yearly');
  String get lifetime => _get('lifetime');
  String get bestValue => _get('bestValue');
  String get savePercent => _get('savePercent');
  String get perMonth => _get('perMonth');
  
  // ============================================
  // SETTINGS
  // ============================================
  
  String get appearance => _get('appearance');
  String get selectTheme => _get('selectTheme');
  String get performance => _get('performance');
  String get lowPowerMode => _get('lowPowerMode');
  String get lowPowerModeDesc => _get('lowPowerModeDesc');
  String get glassEffectIntensity => _get('glassEffectIntensity');
  String get accessibility => _get('accessibility');
  String get largeText => _get('largeText');
  String get largeTextDesc => _get('largeTextDesc');
  String get highContrast => _get('highContrast');
  String get highContrastDesc => _get('highContrastDesc');
  String get about => _get('about');
  String get aboutApp => _get('aboutApp');
  String get privacyPolicy => _get('privacyPolicy');
  String get helpSupport => _get('helpSupport');
  String get version => _get('version');
  
  // ============================================
  // UPSELL
  // ============================================
  
  String get unlockPremiumThemes => _get('unlockPremiumThemes');
  String get goPremium => _get('goPremium');
  String get premiumBannerDesc => _get('premiumBannerDesc');
  String get lockedFeature => _get('lockedFeature');
  String get lockedFeatureDesc => _get('lockedFeatureDesc');
  
  // ============================================
  // MESSAGES
  // ============================================
  
  String get trialStarted => _get('trialStarted');
  String get welcomePremium => _get('welcomePremium');
  String get purchaseError => _get('purchaseError');
  String get restoreSuccess => _get('restoreSuccess');
  String get noPurchasesToRestore => _get('noPurchasesToRestore');
  
  // ============================================
  // CONSENT
  // ============================================
  
  String get cloudBackupConsentTitle => _get('cloudBackupConsentTitle');
  String get cloudBackupConsentDesc => _get('cloudBackupConsentDesc');
  String get dataSharingConsentTitle => _get('dataSharingConsentTitle');
  String get dataSharingConsentDesc => _get('dataSharingConsentDesc');
  String get iUnderstand => _get('iUnderstand');
  String get decline => _get('decline');
  String get accept => _get('accept');
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return AppLocalizations.supportedLocales
      .any((l) => l.languageCode == locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

/// Extension for easy access
extension AppLocalizationsExtension on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}
