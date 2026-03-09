# Store Submission Guide

**App:** AI Listener Hub  
**Version:** 1.0.0  
**Date:** February 20, 2026

---

## Quick Checklist

### Pre-Submission

- [ ] `flutter analyze` passes with zero errors
- [ ] `flutter test` passes all tests
- [ ] Integration tests pass with mock billing
- [ ] Golden tests produce no unexpected diffs
- [ ] Performance profile: 60 FPS on mid-tier device
- [ ] Localization: EN + ID complete
- [ ] Privacy policy URL configured
- [ ] Contact email configured
- [ ] App icons generated (all sizes)
- [ ] Screenshots captured (8 images)
- [ ] Store listing copy prepared

---

## Screenshots Required (8 Images)

### iOS App Store

| # | Screen | Description | Copy (EN) |
|---|--------|-------------|-----------|
| 1 | Onboarding | Welcome screen with app value prop | "Your AI companion for emotional wellness" |
| 2 | Home | Mood selector with aurora background | "Track your mood, start your journey" |
| 3 | Chat | Active conversation with AI | "Always here to listen, 24/7" |
| 4 | Premium Themes | Theme picker showing premium options | "Express yourself with exclusive themes" |
| 5 | Purchase Modal | Premium upsell with pricing | "Unlock premium features" |
| 6 | Trial Success | Post-trial activation screen | "Welcome to Premium!" |
| 7 | Settings | App settings with personalization | "Customize your experience" |
| 8 | Privacy | Privacy/consent screen | "Your privacy, our priority" |

### Google Play Store

Same 8 images as iOS, with additional:
- Feature graphic (1024x500)
- Promo video (optional, 30-120 sec)

---

## App Store Listing Copy

### App Name (30 chars max)
```
AI Listener Hub
```

### Subtitle (30 chars max)
```
Your AI Wellness Companion
```

### Short Description (80 chars max)
```
AI-powered emotional support. Track moods, chat anonymously, find calm.
```

### Full Description (4000 chars max)

**English:**
```
AI Listener Hub — Your Private AI Wellness Companion

Feeling overwhelmed? Need someone to talk to? AI Listener Hub is here for you, 24/7.

FEATURES:
🧠 AI-Powered Chat — Talk to an AI that listens without judgment
📊 Mood Tracking — Log your emotions and see patterns over time
🎨 Beautiful Themes — Personalize with Calm, Dark, Ocean, and more
🔒 Privacy First — Your data stays on your device, encrypted
✨ Premium Features — Unlock exclusive themes and enhanced animations

WHY AI LISTENER HUB?
• Anonymous & Private — No account required, no data sharing
• Always Available — Support whenever you need it
• Non-Judgmental — Talk freely about anything
• Beautiful Design — Calming interface designed for wellness

PREMIUM SUBSCRIPTION:
• Exclusive themes (Ocean Premium, Aurora Luxe)
• Enhanced animations and effects
• Advanced mood insights (coming soon)
• Cloud backup option (coming soon)

Try 7 days free, then $4.99/month or $29.99/year (save 40%).

PRIVACY & SECURITY:
• Local-first storage with encryption
• Optional cloud backup with your consent
• No ads, no data selling
• Read our Privacy Policy: [URL]

SUPPORT:
Email: support@ailistenerhub.com

---

Note: AI Listener Hub is not a replacement for professional mental health care. If you're in crisis, please contact emergency services or a mental health professional.
```

**Indonesian:**
```
AI Listener Hub — Teman Kesehatan Mental AI Pribadimu

Merasa kewalahan? Butuh seseorang untuk diajak bicara? AI Listener Hub siap membantu, 24/7.

FITUR:
🧠 Obrolan Bertenaga AI — Bicara dengan AI yang mendengarkan tanpa menghakimi
📊 Pelacakan Suasana Hati — Catat emosimu dan lihat pola dari waktu ke waktu
🎨 Tema Indah — Personalkan dengan Calm, Dark, Ocean, dan lainnya
🔒 Privasi Utama — Datamu tetap di perangkat, terenkripsi
✨ Fitur Premium — Buka tema eksklusif dan animasi yang ditingkatkan

MENGAPA AI LISTENER HUB?
• Anonim & Pribadi — Tidak perlu akun, tidak ada berbagi data
• Selalu Tersedia — Dukungan kapan pun kamu membutuhkannya
• Tanpa Menghakimi — Bicara bebas tentang apa saja
• Desain Indah — Antarmuka menenangkan yang dirancang untuk kesehatan

LANGGANAN PREMIUM:
• Tema eksklusif (Ocean Premium, Aurora Luxe)
• Animasi dan efek yang ditingkatkan
• Wawasan suasana hati lanjutan (segera hadir)
• Opsi cadangan cloud (segera hadir)

Coba gratis 7 hari, kemudian Rp79.000/bulan atau Rp449.000/tahun (hemat 40%).

PRIVASI & KEAMANAN:
• Penyimpanan lokal dengan enkripsi
• Cadangan cloud opsional dengan persetujuanmu
• Tanpa iklan, tanpa penjualan data
• Baca Kebijakan Privasi kami: [URL]

DUKUNGAN:
Email: support@ailistenerhub.com

---

Catatan: AI Listener Hub bukan pengganti perawatan kesehatan mental profesional. Jika kamu dalam krisis, silakan hubungi layanan darurat atau profesional kesehatan mental.
```

---

## Keywords (100 chars max)

**English:**
```
AI chat, mental health, mood tracker, wellness, therapy, emotional support, anxiety, stress relief
```

**Indonesian:**
```
obrolan AI, kesehatan mental, pelacak suasana hati, kesejahteraan, terapi, dukungan emosional
```

---

## Age Rating

### iOS
- **Category:** Health & Fitness
- **Age Rating:** 12+
- **Reasons:** Infrequent/Mild Medical/Treatment Information

### Android
- **Category:** Health & Fitness
- **Content Rating:** Teen
- **Reasons:** Reference to mental health topics

---

## Permissions Required

| Permission | Purpose | Required |
|------------|---------|----------|
| Internet | AI chat functionality | Yes |
| Storage (optional) | Backup data locally | No |
| Biometric (optional) | App lock security | No |

---

## Privacy Policy Placeholders

### Required URLs

```dart
// lib/core/config/app_config.dart
class AppConfig {
  static const String privacyPolicyUrl = 'https://ailistenerhub.com/privacy';
  static const String termsOfServiceUrl = 'https://ailistenerhub.com/terms';
  static const String supportEmail = 'support@ailistenerhub.com';
  static const String appWebsite = 'https://ailistenerhub.com';
}
```

### Privacy Policy Template

Create `PRIVACY_POLICY.md`:

```markdown
# Privacy Policy

**Last Updated:** February 20, 2026

## Introduction

AI Listener Hub ("we", "our", or "us") is committed to protecting your privacy.

## Data We Collect

### Local Data (Stored on Your Device)
- Chat messages
- Mood entries
- App preferences
- Theme settings

### Optional Cloud Data (With Your Consent)
- Encrypted backup of local data

## How We Use Your Data

- Provide AI chat functionality
- Track mood patterns (local only)
- Improve app experience

## Data Security

- Local storage is encrypted
- Cloud backups use AES-256 encryption
- We never sell your data

## Your Rights

- Access your data
- Delete your data
- Export your data
- Opt out of cloud backup

## Contact

Email: support@ailistenerhub.com
```

---

## Build & Upload Commands

### iOS

```bash
# Build release
flutter build ios --release

# Upload to App Store Connect
xcrun altool --upload-app --type ios -f build/ios/ipa/*.ipa --apiKey your_key --apiIssuer your_issuer
```

### Android

```bash
# Build App Bundle (recommended)
flutter build appbundle --release

# Or build APK
flutter build apk --release

# Upload to Play Console manually or use fastlane
```

---

## Post-Submission

### Monitoring

- Track crash reports (Firebase Crashlytics)
- Monitor analytics events
- Respond to user reviews
- Update app based on feedback

### Update Cycle

- Critical fixes: Within 48 hours
- Feature updates: Monthly
- Major releases: Quarterly

---

**Submission Date:** ___________  
**App Store Status:** ___________  
**Play Store Status:** ___________
