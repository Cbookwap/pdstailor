# Firebase Setup Guide

## Step 1: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Click **"Add project"**
3. Enter project name: **"PDSTailor"** (or your preferred name)
4. Disable Google Analytics (optional, can enable later)
5. Click **"Create project"**

---

## Step 2: Add Android App

### 2.1 Register Android App

1. In Firebase Console, click **"Add app"** → Select **Android**
2. **Android package name**: Get it from `android/app/build.gradle`
   - Look for `applicationId` (e.g., `com.peculiardigitals.tailor_assistant`)
3. **App nickname**: "PDSTailor Android" (optional)
4. Click **"Register app"**

### 2.2 Download google-services.json

1. Download the `google-services.json` file
2. Place it in: `android/app/google-services.json`

### 2.3 Update Android Configuration

**File: `android/build.gradle`** (project level)

```gradle
buildscript {
    dependencies {
        // Add this line
        classpath 'com.google.gms:google-services:4.4.0'
    }
}
```

**File: `android/app/build.gradle`** (app level)

Add at the **bottom** of the file:

```gradle
apply plugin: 'com.google.gms.google-services'
```

Also update `minSdkVersion` to at least 21:

```gradle
defaultConfig {
    minSdkVersion 21  // Update this
}
```

---

## Step 3: Add iOS App (Optional - if building for iOS)

### 3.1 Register iOS App

1. In Firebase Console, click **"Add app"** → Select **iOS**
2. **iOS bundle ID**: Get it from `ios/Runner.xcodeproj/project.pbxproj`
   - Look for `PRODUCT_BUNDLE_IDENTIFIER`
3. Click **"Register app"**

### 3.2 Download GoogleService-Info.plist

1. Download the `GoogleService-Info.plist` file
2. Open Xcode: `open ios/Runner.xcworkspace`
3. Drag `GoogleService-Info.plist` into `Runner` folder in Xcode
4. Make sure **"Copy items if needed"** is checked

### 3.3 Update iOS Configuration

No additional configuration needed for basic setup.

---

## Step 4: Install Dependencies

Run this command:

```bash
flutter pub get
```

---

## Step 5: Update main.dart

The code is already updated! Firebase will initialize automatically.

---

## Step 6: Test Firebase

### 6.1 Run the App

```bash
flutter run
```

Check the console for:
- ✅ "Firebase initialized successfully"
- ✅ "FCM Token: ..." (your device token)

### 6.2 Send Test Notification

1. Go to Firebase Console → **Cloud Messaging**
2. Click **"Send your first message"**
3. Enter notification title and text
4. Click **"Send test message"**
5. Paste your FCM token (from console)
6. Click **"Test"**

You should receive a notification!

---

## Step 7: Get Your Android Package Name

Run this command to find your package name:

```bash
type android\app\build.gradle | findstr applicationId
```

Or open `android/app/build.gradle` and look for:

```gradle
defaultConfig {
    applicationId "com.example.yourapp"  // This is your package name
}
```

---

## Firebase Features Enabled

### ✅ Cloud Messaging (Push Notifications)
- Send notifications when app is closed
- Background notifications
- Foreground notifications
- Notification tap handling

### ✅ Analytics (Optional)
- Track user behavior
- Monitor feature usage
- User engagement metrics

### ✅ Crashlytics (Optional)
- Automatic crash reporting
- Error tracking
- Performance insights

---

## Configuration Files Needed

### Android:
- ✅ `android/app/google-services.json` (from Firebase Console)
- ✅ `android/build.gradle` (add google-services plugin)
- ✅ `android/app/build.gradle` (apply plugin)

### iOS (if building for iOS):
- ✅ `ios/Runner/GoogleService-Info.plist` (from Firebase Console)

---

## Testing Checklist

- [ ] Firebase project created
- [ ] Android app registered
- [ ] `google-services.json` downloaded and placed
- [ ] `android/build.gradle` updated
- [ ] `android/app/build.gradle` updated
- [ ] `flutter pub get` executed
- [ ] App runs without errors
- [ ] FCM token printed in console
- [ ] Test notification received

---

## Troubleshooting

### "google-services.json not found"
- Make sure file is in `android/app/google-services.json`
- Run `flutter clean` then `flutter pub get`

### "No FCM token"
- Check internet connection
- Verify `google-services.json` is correct
- Check Firebase Console for app registration

### "Notifications not received"
- Check notification permissions
- Verify FCM token is correct
- Test with Firebase Console test message

---

## Next Steps

1. **Complete Android setup** (Steps 1-7)
2. **Test notifications**
3. **Integrate with your notification system**
4. **Send notifications from Supabase** (using Edge Functions)

---

## Free Tier Limits

Firebase Spark Plan (Free):
- ✅ Cloud Messaging: **Unlimited**
- ✅ Analytics: **Unlimited events**
- ✅ Crashlytics: **Unlimited**
- ✅ Performance: **Free tier available**

**Perfect for your app!** 🎉
