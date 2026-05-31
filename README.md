# CV / Resume Builder — Flutter App

> **Play Store-ready** professional resume builder with in-app purchases, AdMob ads, and 8 premium templates.

---

## 📁 Project Structure

```
lib/
├── main.dart                          # App entry, providers, routing
├── models/
│   ├── cv_model.dart                  # All data models (Hive)
│   └── cv_model.g.dart                # Hive adapters (generated)
├── providers/
│   └── cv_provider.dart               # CV state management
├── services/
│   ├── pdf_service.dart               # PDF generation (A4)
│   ├── premium_service.dart           # IAP + premium logic
│   └── template_service.dart          # Template definitions
├── theme/
│   └── app_theme.dart                 # Material 3 design system
└── screens/
    ├── onboarding/
    │   └── onboarding_screen.dart     # 3-step intro
    ├── home/
    │   └── home_screen.dart           # CV list + stats
    ├── editor/
    │   ├── editor_screen.dart         # Main editing hub
    │   ├── template_selector_screen.dart
    │   └── sections/
    │       ├── personal_info_section.dart
    │       ├── summary_section.dart
    │       ├── experience_section.dart
    │       ├── education_section.dart
    │       ├── skills_section.dart
    │       ├── projects_section.dart
    │       ├── certifications_section.dart
    │       └── languages_section.dart
    ├── preview/
    │   └── preview_screen.dart        # Live preview + share
    └── settings/
        ├── settings_screen.dart
        └── premium_screen.dart        # Paywall / IAP
```

---

## 🚀 Setup Instructions

### 1. Install Flutter
```bash
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

### 2. Add Fonts
Download [Poppins](https://fonts.google.com/specimen/Poppins) and place in:
```
assets/fonts/Poppins-Regular.ttf
assets/fonts/Poppins-Medium.ttf
assets/fonts/Poppins-SemiBold.ttf
assets/fonts/Poppins-Bold.ttf
```

### 3. Add placeholder images
```
assets/images/       ← app logo, illustrations
assets/templates/    ← template preview images (modern.png, executive.png, etc.)
```

### 4. Run
```bash
flutter run
```

---

## 💰 Monetization Setup

### A) In-App Purchases (Primary revenue)

1. Open [Google Play Console](https://play.google.com/console)
2. Create app → **Monetize → In-app products**
3. Create these Product IDs exactly:
   - `cv_builder_premium_monthly` → ₹199/mo or $2.99/mo
   - `cv_builder_premium_yearly` → ₹999/yr or $14.99/yr
   - `cv_builder_premium_lifetime` → ₹1999 or $29.99 one-time
4. Set as **Non-consumable subscriptions**

### B) AdMob (Free tier monetization)

1. Create account at [admob.google.com](https://admob.google.com)
2. Create app → get **App ID** → replace in `AndroidManifest.xml`:
   ```xml
   android:value="ca-app-pub-YOUR_ID~YOUR_APP_ID"
   ```
3. Create **Banner Ad Unit** and **Interstitial Ad Unit**
4. Add banner to home screen:
   ```dart
   // In home_screen.dart, add AdWidget from google_mobile_ads
   BannerAd(
     adUnitId: 'ca-app-pub-YOUR_UNIT_ID',
     size: AdSize.banner,
     ...
   )
   ```

### Free vs Pro limits
| Feature              | Free | Pro |
|---------------------|------|-----|
| Templates           | 1    | 8   |
| Max CVs             | 2    | ∞   |
| PDF watermark       | Yes  | No  |
| AdMob ads           | Yes  | No  |

---

## 📱 Play Store Publishing Checklist

### App Config (app/build.gradle)
```gradle
android {
    compileSdkVersion 34
    defaultConfig {
        applicationId "com.yourname.cvresumebuilder"  // CHANGE THIS
        minSdkVersion 21
        targetSdkVersion 34
        versionCode 1
        versionName "1.0.0"
    }
    buildTypes {
        release {
            signingConfig signingConfigs.release
            minifyEnabled true
            proguardFiles getDefaultProguardFile('proguard-android.txt'), 'proguard-rules.pro'
        }
    }
}
```

### Build Release APK/AAB
```bash
# AAB (required for Play Store)
flutter build appbundle --release

# APK (for direct distribution)
flutter build apk --release --split-per-abi
```

Output: `build/app/outputs/bundle/release/app-release.aab`

### Play Store Requirements
- [ ] App icon: 512×512 PNG
- [ ] Feature graphic: 1024×500 PNG
- [ ] Screenshots: min 2, recommended 8 (phone + tablet)
- [ ] Short description: ≤80 chars
- [ ] Full description: ≤4000 chars
- [ ] Privacy Policy URL (required for IAP apps)
- [ ] Content rating questionnaire
- [ ] Signing keystore created

### Create Signing Keystore
```bash
keytool -genkey -v -keystore cv_builder.keystore \
  -alias cv_builder -keyalg RSA -keysize 2048 -validity 10000
```

Add to `android/key.properties`:
```
storePassword=your_store_password
keyPassword=your_key_password
keyAlias=cv_builder
storeFile=../cv_builder.keystore
```

---

## 🎨 Adding More Templates

1. Add to `TemplateService.templates` list in `template_service.dart`
2. Add PDF generation method in `pdf_service.dart`
3. Add switch case in `PDFService.generatePDF()`
4. Add preview image to `assets/templates/`

---

## 📊 Suggested App Store Metadata

**App Name:** CV Resume Builder - PDF Maker

**Short Description:**
Create professional resumes & CVs. Export PDF instantly. Get hired faster.

**Keywords:**
resume builder, CV maker, job application, PDF resume, curriculum vitae, career, job search

**Category:** Business / Productivity

---

## 🔧 Key Dependencies

| Package | Purpose |
|---------|---------|
| `hive` + `hive_flutter` | Local CV storage |
| `pdf` + `printing` | A4 PDF generation |
| `provider` | State management |
| `in_app_purchase` | Premium IAP |
| `google_mobile_ads` | AdMob |
| `share_plus` | Share PDF |
| `image_picker` | Profile photo |
| `google_fonts` | Poppins font |
| `flutter_animate` | UI animations |

---

## 💡 Future Features (v2.0)

- [ ] AI-powered summary generator (Gemini API)
- [ ] Cover letter builder
- [ ] Job match score analyzer
- [ ] Cloud backup (Firebase)
- [ ] Multiple language support
- [ ] LinkedIn import
- [ ] QR code on CV

---

*Built with Flutter 3.x • Targets Android 5.0+ (API 21+)*
