# 🔥 Firebase Quick Start Guide

## ✅ What's Already Done

1. **✅ Firebase packages added** to `pubspec.yaml`
2. **✅ FirebaseService created** (`lib/core/services/firebase_service.dart`)
3. **✅ main.dart updated** to initialize Firebase
4. **✅ Dependencies installed** (`flutter pub get` completed)

---

## 📋 What You Need to Do

### Step 1: Create Firebase Project (5 minutes)

1. Go to: https://console.firebase.google.com
2. Click **"Add project"**
3. Project name: **"PDSTailor"**
4. Disable Google Analytics (or enable if you want)
5. Click **"Create project"**
6. Wait for project creation
7. Click **"Continue"**

---

### Step 2: Add Android App to Firebase

#### 2.1 Get Your Android Package Name

Run this command to find your package name:

```bash
flutter create --list-samples=samples.json
```

Or check your `android/app/build.gradle` file for `applicationId`.

**Common format**: `com.peculiardigitals.tailor_assistant`

#### 2.2 Register Android App in Firebase

1. In Firebase Console, click the **Android icon** (or "Add app")
2. **Android package name**: Enter your package name (e.g., `com.peculiardigitals.tailor_assistant`)
3. **App nickname**: "PDSTailor Android" (optional)
4. **Debug signing certificate SHA-1**: Leave blank for now (optional)
5. Click **"Register app"**

#### 2.3 Download google-services.json

1. Click **"Download google-services.json"**
2. Save the file
3. **IMPORTANT**: Place it in `android/app/google-services.json`

---

### Step 3: Update Android Configuration

#### 3.1 Update `android/build.gradle` (Project level)

Open `android/build.gradle` and add:

```gradle
buildscript {
    repositories {
        google()
        mavenCentral()
    }
    
    dependencies {
        classpath 'com.android.tools.build:gradle:7.3.0'
        classpath 'org.jetbrains.kotlin:kotlin-gradle-plugin:1.7.10'
        // ADD THIS LINE:
        classpath 'com.google.gms:google-services:4.4.0'
    }
}
```

#### 3.2 Update `android/app/build.gradle` (App level)

Open `android/app/build.gradle`:

**At the TOP** (after `plugins` or first line):
```gradle
apply plugin: 'com.android.application'
apply plugin: 'kotlin-android'
// ADD THIS LINE:
apply plugin: 'com.google.gms.google-services'
```

**Update minSdkVersion** (in `defaultConfig` section):
```gradle
defaultConfig {
    minSdkVersion 21  // Change from 19 or lower to 21
    targetSdkVersion flutter.targetSdkVersion
}
```

---

### Step 4: Enable Cloud Messaging in Firebase

1. In Firebase Console, go to **"Build"** → **"Cloud Messaging"**
2. Click **"Get started"** (if prompted)
3. That's it! Cloud Messaging is now enabled

---

### Step 5: Test Firebase Setup

#### 5.1 Run the App

```bash
flutter clean
flutter pub get
flutter run
```

#### 5.2 Check Console Output

Look for these messages:
```
✅ Firebase initialized successfully
✅ User granted notification permission
📱 FCM Token: [your-device-token]
✅ Firebase Messaging initialized
```

**Copy the FCM Token** - you'll need it for testing!

#### 5.3 Send Test Notification

1. Go to Firebase Console → **Cloud Messaging**
2. Click **"Send your first message"**
3. **Notification title**: "Test Notification"
4. **Notification text**: "Firebase is working!"
5. Click **"Send test message"**
6. **Paste your FCM token** (from console)
7. Click **"Test"**

**You should receive a notification!** 🎉

---

## 🎯 Quick Checklist

- [ ] Firebase project created
- [ ] Android app registered in Firebase
- [ ] `google-services.json` downloaded
- [ ] `google-services.json` placed in `android/app/`
- [ ] `android/build.gradle` updated (added google-services classpath)
- [ ] `android/app/build.gradle` updated (applied plugin)
- [ ] `minSdkVersion` set to 21 or higher
- [ ] `flutter clean` executed
- [ ] `flutter pub get` executed
- [ ] App runs without errors
- [ ] FCM token appears in console
- [ ] Test notification received

---

## 📱 Finding Your Package Name

### Method 1: Check pubspec.yaml
Your package name is usually based on your app name in `pubspec.yaml`.

Example:
- App name: `tailor_assistant`
- Package: `com.peculiardigitals.tailor_assistant`

### Method 2: Check android/app/build.gradle
Look for:
```gradle
defaultConfig {
    applicationId "com.example.yourapp"  // This is your package name
}
```

### Method 3: Use Flutter Command
```bash
flutter config --list
```

---

## 🐛 Troubleshooting

### "google-services.json not found"
**Solution**: Make sure the file is in `android/app/google-services.json` (not in `android/`)

### "No FCM token printed"
**Solution**: 
- Check internet connection
- Verify `google-services.json` is correct
- Make sure Firebase project is active

### "Build failed: google-services plugin"
**Solution**:
- Verify `android/build.gradle` has the classpath
- Verify `android/app/build.gradle` applies the plugin
- Run `flutter clean` then `flutter pub get`

### "Minimum SDK version error"
**Solution**: Update `minSdkVersion` to 21 in `android/app/build.gradle`

---

## 🎉 What You Get

### Push Notifications
- ✅ Notifications when app is closed
- ✅ Notifications when app is in background
- ✅ Notifications when app is open
- ✅ Tap to open app and navigate

### Analytics (Optional)
- ✅ Track user behavior
- ✅ Monitor feature usage
- ✅ User engagement metrics

### Crashlytics (Optional)
- ✅ Automatic crash reporting
- ✅ Error tracking
- ✅ Performance insights

---

## 💰 Cost

**FREE!** Firebase Spark Plan includes:
- ✅ Unlimited Cloud Messaging
- ✅ Unlimited Analytics events
- ✅ Unlimited Crashlytics reports
- ✅ 10GB storage
- ✅ 1GB/day bandwidth

Perfect for your app! 🚀

---

## 📚 Next Steps

After Firebase is working:

1. **Integrate with Supabase**
   - Send FCM tokens to Supabase
   - Trigger notifications from Supabase Edge Functions

2. **Customize Notifications**
   - Add notification icons
   - Add notification sounds
   - Add notification actions

3. **Test Scenarios**
   - Order status updates
   - Payment reminders
   - Appointment reminders

---

## 🆘 Need Help?

If you get stuck:
1. Check the error message carefully
2. Verify all files are in correct locations
3. Run `flutter clean` and `flutter pub get`
4. Check Firebase Console for app registration
5. Verify `google-services.json` matches your package name

---

**Ready to set up Firebase? Follow Steps 1-5 above!** 🔥
