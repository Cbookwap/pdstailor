# PDSTailor Assistant - Production Deployment Guide

## 📋 Table of Contents
1. [Pre-Deployment Checklist](#pre-deployment-checklist)
2. [Supabase Production Setup](#supabase-production-setup)
3. [Firebase Configuration](#firebase-configuration)
4. [Environment Configuration](#environment-configuration)
5. [Building for Production](#building-for-production)
6. [App Store Submission](#app-store-submission)
7. [Post-Deployment](#post-deployment)

---

## Pre-Deployment Checklist

### Code Preparation
- [ ] All features tested locally
- [ ] No console errors or warnings
- [ ] All TODO comments resolved
- [ ] Code reviewed and optimized
- [ ] Unused imports removed
- [ ] Debug prints removed

### Assets & Branding
- [ ] App icon created (1024x1024)
- [ ] Splash screen designed
- [ ] App name finalized
- [ ] Color scheme finalized
- [ ] All images optimized

### Legal & Compliance
- [ ] Privacy policy written
- [ ] Terms of service written
- [ ] Data handling documented
- [ ] GDPR compliance checked (if applicable)

---

## Supabase Production Setup

### Step 1: Create Production Project

1. Go to [Supabase Dashboard](https://app.supabase.com)
2. Click "New Project"
3. Fill in details:
   - **Name**: PDSTailor Production
   - **Database Password**: (Generate strong password)
   - **Region**: Choose closest to your users
4. Wait for project to be created

### Step 2: Execute Database Schema

1. Open SQL Editor in Supabase Dashboard
2. Copy contents of `COMPLETE_SCHEMA.sql`
3. Execute the script
4. Verify all tables created:
   - profiles
   - customers
   - measurements
   - orders
   - order_status_history
   - appointments
   - payments
   - portfolio_items
   - notifications
   - quotes
   - inventory_items

### Step 3: Configure Storage Buckets

```sql
-- Create storage buckets
INSERT INTO storage.buckets (id, name, public)
VALUES 
  ('profile-pictures', 'profile-pictures', true),
  ('order-images', 'order-images', false),
  ('portfolio-images', 'portfolio-images', true);

-- Set up storage policies
CREATE POLICY "Public read access"
ON storage.objects FOR SELECT
USING (bucket_id = 'profile-pictures' OR bucket_id = 'portfolio-images');

CREATE POLICY "Authenticated users can upload"
ON storage.objects FOR INSERT
WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Users can update own files"
ON storage.objects FOR UPDATE
USING (auth.uid()::text = owner);

CREATE POLICY "Users can delete own files"
ON storage.objects FOR DELETE
USING (auth.uid()::text = owner);
```

### Step 4: Configure Authentication

1. Go to Authentication > Settings
2. Enable Email authentication
3. Configure email templates:
   - Confirmation email
   - Password reset email
   - Magic link email
4. Set Site URL: `https://your-app-url.com`
5. Add Redirect URLs if needed

### Step 5: Get API Keys

1. Go to Settings > API
2. Copy these values:
   - **Project URL**: `https://xxxxx.supabase.co`
   - **Anon Public Key**: `eyJhbGc...`
   - **Service Role Key**: `eyJhbGc...` (Keep secret!)

---

## Firebase Configuration

### Step 1: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Click "Add Project"
3. Enter project name: "PDSTailor"
4. Enable Google Analytics (recommended)
5. Create project

### Step 2: Add Android App

1. Click "Add App" > Android
2. Enter package name: `com.pdstailor.assistant` (from `android/app/build.gradle`)
3. Download `google-services.json`
4. Place in `android/app/` directory
5. Follow setup instructions

### Step 3: Add iOS App

1. Click "Add App" > iOS
2. Enter bundle ID: `com.pdstailor.assistant` (from Xcode)
3. Download `GoogleService-Info.plist`
4. Add to Xcode project (Runner folder)
5. Follow setup instructions

### Step 4: Enable Cloud Messaging

1. Go to Project Settings > Cloud Messaging
2. Enable Cloud Messaging API
3. Copy Server Key (for backend if needed)

### Step 5: Configure Flutter

Add to `pubspec.yaml`:
```yaml
dependencies:
  firebase_core: ^2.24.0
  firebase_messaging: ^14.7.6
  firebase_analytics: ^10.8.0
  firebase_crashlytics: ^3.4.8
```

Initialize in `main.dart`:
```dart
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MyApp());
}
```

---

## Environment Configuration

### Step 1: Create Environment Files

Create `.env` file in project root:
```env
# Supabase Configuration
SUPABASE_URL=https://xxxxx.supabase.co
SUPABASE_ANON_KEY=eyJhbGc...

# App Configuration
APP_NAME=PDSTailor Assistant
APP_VERSION=1.0.0
ENVIRONMENT=production
```

### Step 2: Update Code to Use Environment Variables

Install package:
```yaml
dependencies:
  flutter_dotenv: ^5.1.0
```

Load in `main.dart`:
```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  await dotenv.load(fileName: ".env");
  runApp(MyApp());
}
```

Use in code:
```dart
final supabaseUrl = dotenv.env['SUPABASE_URL']!;
final supabaseKey = dotenv.env['SUPABASE_ANON_KEY']!;
```

### Step 3: Update Supabase Initialization

Update `lib/core/services/supabase_service.dart`:
```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  SupabaseClient? _client;

  Future<void> initialize() async {
    await Supabase.initialize(
      url: dotenv.env['SUPABASE_URL']!,
      anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
    );
    _client = Supabase.instance.client;
  }

  SupabaseClient? get client => _client;
}
```

---

## Building for Production

### Android Build

#### Step 1: Configure App Signing

1. Generate keystore:
```bash
keytool -genkey -v -keystore ~/pdstailor-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias pdstailor
```

2. Create `android/key.properties`:
```properties
storePassword=your_store_password
keyPassword=your_key_password
keyAlias=pdstailor
storeFile=/path/to/pdstailor-key.jks
```

3. Update `android/app/build.gradle`:
```gradle
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}

android {
    ...
    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
            storePassword keystoreProperties['storePassword']
        }
    }
    buildTypes {
        release {
            signingConfig signingConfigs.release
        }
    }
}
```

#### Step 2: Update App Details

Update `android/app/src/main/AndroidManifest.xml`:
```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="com.pdstailor.assistant">
    
    <application
        android:label="PDSTailor"
        android:icon="@mipmap/ic_launcher">
        ...
    </application>
</manifest>
```

#### Step 3: Build APK/App Bundle

```bash
# Clean build
flutter clean
flutter pub get

# Generate Hive adapters
flutter packages pub run build_runner build --delete-conflicting-outputs

# Build APK (for testing)
flutter build apk --release

# Build App Bundle (for Play Store)
flutter build appbundle --release
```

Output files:
- APK: `build/app/outputs/flutter-apk/app-release.apk`
- Bundle: `build/app/outputs/bundle/release/app-release.aab`

### iOS Build

#### Step 1: Configure Xcode Project

1. Open `ios/Runner.xcworkspace` in Xcode
2. Select Runner in project navigator
3. Update:
   - **Display Name**: PDSTailor
   - **Bundle Identifier**: com.pdstailor.assistant
   - **Version**: 1.0.0
   - **Build**: 1

#### Step 2: Configure Signing

1. Select "Signing & Capabilities"
2. Enable "Automatically manage signing"
3. Select your Team
4. Verify provisioning profile

#### Step 3: Build for Release

```bash
# Clean build
flutter clean
flutter pub get

# Build iOS
flutter build ios --release
```

#### Step 4: Archive in Xcode

1. Open Xcode
2. Select "Any iOS Device" as target
3. Product > Archive
4. Wait for archive to complete
5. Click "Distribute App"
6. Follow App Store Connect workflow

---

## App Store Submission

### Google Play Store

#### Step 1: Create App Listing

1. Go to [Google Play Console](https://play.google.com/console)
2. Create new app
3. Fill in app details:
   - **App name**: PDSTailor Assistant
   - **Default language**: English
   - **App or game**: App
   - **Free or paid**: Free

#### Step 2: Prepare Store Listing

**Short description** (80 characters):
```
Professional tailor management app for orders, customers, and appointments
```

**Full description** (4000 characters):
```
PDSTailor Assistant is a comprehensive business management solution designed specifically for professional tailors and fashion designers.

KEY FEATURES:

📋 Order Management
• Track orders through 12-stage workflow
• Set priorities and deadlines
• Manage fabric details and special instructions
• Upload reference images

👥 Customer Management
• Maintain detailed customer profiles
• Store measurements and preferences
• Track order history and payments
• WhatsApp integration for easy communication

📅 Appointment Scheduling
• Schedule fittings, measurements, and pickups
• Calendar view of all appointments
• Automatic reminders

💰 Payment Tracking
• Record deposits and final payments
• Multiple payment methods
• Track outstanding balances
• Generate receipts

📊 Business Dashboard
• Real-time business statistics
• Revenue tracking
• Pending orders overview
• Today's appointments

🎨 Portfolio Management
• Showcase your work
• Organize by style category
• Share with potential customers

📱 Customer Portal
• Customers can track their orders
• View appointment schedules
• Check payment status
• Update profile information

✨ Additional Features
• Offline support
• Cloud sync with Supabase
• Quote generation
• Notification system
• Multi-language support (coming soon)

Perfect for:
• Professional tailors
• Fashion designers
• Clothing alteration shops
• Custom clothing businesses

Download PDSTailor Assistant today and streamline your tailoring business!
```

#### Step 3: Upload Assets

Required assets:
- **App icon**: 512x512 PNG
- **Feature graphic**: 1024x500 PNG
- **Screenshots**: Minimum 2, recommended 8
  - Phone: 1080x1920 or 1440x2560
  - Tablet: 1536x2048 or 2048x2732

#### Step 4: Content Rating

1. Complete questionnaire
2. Select appropriate categories
3. Generate rating

#### Step 5: Upload App Bundle

1. Go to "Release" > "Production"
2. Create new release
3. Upload `app-release.aab`
4. Add release notes
5. Review and rollout

### Apple App Store

#### Step 1: Create App Store Connect Listing

1. Go to [App Store Connect](https://appstoreconnect.apple.com)
2. Click "My Apps" > "+"
3. Select "New App"
4. Fill in:
   - **Platform**: iOS
   - **Name**: PDSTailor Assistant
   - **Primary Language**: English
   - **Bundle ID**: com.pdstailor.assistant
   - **SKU**: pdstailor-001

#### Step 2: Prepare App Information

**Subtitle** (30 characters):
```
Tailor Business Management
```

**Description** (4000 characters):
(Use same as Google Play)

**Keywords** (100 characters):
```
tailor,sewing,fashion,orders,customers,appointments,business,management,clothing,alterations
```

**Support URL**:
```
https://your-website.com/support
```

**Privacy Policy URL**:
```
https://your-website.com/privacy
```

#### Step 3: Upload Screenshots

Required sizes:
- 6.5" Display: 1284x2778
- 5.5" Display: 1242x2208
- 12.9" iPad Pro: 2048x2732

#### Step 4: Submit Build

1. Upload build via Xcode (Archive > Distribute)
2. Wait for processing (15-30 minutes)
3. Select build in App Store Connect
4. Fill in "What's New" section
5. Submit for review

---

## Post-Deployment

### Monitoring

#### Set Up Analytics

1. Firebase Analytics:
```dart
FirebaseAnalytics analytics = FirebaseAnalytics.instance;

// Track events
analytics.logEvent(
  name: 'order_created',
  parameters: {'order_id': orderId},
);
```

2. Track key metrics:
   - Daily active users
   - Order creation rate
   - Payment recording rate
   - Appointment booking rate
   - User retention

#### Set Up Crash Reporting

```dart
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

void main() async {
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;
  runApp(MyApp());
}
```

### Maintenance

#### Regular Tasks

**Daily:**
- Monitor crash reports
- Check user reviews
- Respond to support emails

**Weekly:**
- Review analytics
- Check performance metrics
- Plan bug fixes

**Monthly:**
- Review feature requests
- Plan updates
- Analyze user retention

#### Update Process

1. Fix bugs and add features
2. Update version in `pubspec.yaml`:
```yaml
version: 1.0.1+2  # version+build_number
```
3. Test thoroughly
4. Build new release
5. Submit to stores
6. Monitor rollout

### Support

#### Set Up Support Channels

1. **Email**: support@pdstailor.com
2. **In-app feedback form**
3. **FAQ page**
4. **Video tutorials** (optional)

#### Common Issues & Solutions

Document common issues and solutions for quick reference.

---

## Checklist Summary

### Before Launch
- [ ] Database deployed to production
- [ ] Storage buckets configured
- [ ] Firebase configured
- [ ] Environment variables set
- [ ] App signed for release
- [ ] Privacy policy published
- [ ] Terms of service published
- [ ] Support email configured
- [ ] Analytics enabled
- [ ] Crash reporting enabled

### Launch Day
- [ ] Submit to Google Play
- [ ] Submit to App Store
- [ ] Monitor for crashes
- [ ] Monitor user feedback
- [ ] Respond to reviews

### Week 1
- [ ] Daily crash monitoring
- [ ] Respond to all feedback
- [ ] Fix critical bugs
- [ ] Prepare hotfix if needed

---

## Resources

- [Flutter Deployment Docs](https://docs.flutter.dev/deployment)
- [Supabase Docs](https://supabase.com/docs)
- [Firebase Docs](https://firebase.google.com/docs)
- [Google Play Console](https://play.google.com/console)
- [App Store Connect](https://appstoreconnect.apple.com)

---

**Good luck with your deployment! 🚀**
