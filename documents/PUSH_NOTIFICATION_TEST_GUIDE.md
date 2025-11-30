# 📱 Push Notification Testing Guide (No USB Required)

## Method 1: Using ADB Wireless (Easiest)

### Step 1: Enable Wireless Debugging on Your Phone
1. Go to **Settings** → **Developer Options**
2. Enable **Wireless Debugging**
3. Tap **Wireless Debugging** to see the IP and Port
4. Note the IP address (e.g., `192.168.1.100:5555`)

### Step 2: Connect from Your PC
```bash
# Connect to your phone
adb connect 192.168.1.100:5555

# Check if connected
adb devices

# View logs to get FCM token
adb logcat | findstr "FCM Token"
```

### Step 3: Get FCM Token from Logs
When you open the app, look for:
```
📱 FCM Token: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

Copy the entire token!

---

## Method 2: Add Token Display in App (Rebuild Required)

I've created a screen to display your FCM token. You need to:

### Step 1: Add Route to Router

Open `lib/core/router.dart` and add this route:

```dart
GoRoute(
  path: '/settings/fcm-token',
  builder: (context, state) => const FcmTokenScreen(),
),
```

### Step 2: Rebuild APK
```bash
flutter build apk --release
```

### Step 3: Install New APK
- Copy new APK to phone
- Install it
- Open app → Settings → "FCM Token (Testing)"
- Copy the token

---

## Method 3: Use Firebase Console Directly (No Token Needed)

### Send to All Devices:

1. Go to Firebase Console: https://console.firebase.google.com
2. Select your project (PDSTailor)
3. Go to **Engage** → **Messaging**
4. Click **"Create your first campaign"** or **"New campaign"**
5. Select **"Firebase Notification messages"**
6. Fill in:
   - **Notification title**: "Test Notification"
   - **Notification text**: "Hello from Firebase! 🎉"
7. Click **"Next"**
8. **Target**: Select "User segment" → "All users"
9. Click **"Next"**
10. **Scheduling**: "Now"
11. Click **"Review"**
12. Click **"Publish"**

**All devices with your app will receive the notification!**

---

## Method 4: Check Logcat Online

If you have wireless debugging enabled:

```bash
# Start logcat and save to file
adb logcat > logcat.txt

# Open the app on your phone
# Press Ctrl+C to stop logcat

# Search for FCM token in logcat.txt
```

---

## 🎯 Recommended: Method 3 (Send to All Users)

**This is the easiest way!**

1. Open Firebase Console
2. Go to Messaging
3. Create campaign
4. Target "All users"
5. Send!

**Your phone will receive the notification immediately!**

---

## ✅ What to Expect:

### When App is Open:
- Notification appears in notification tray
- You can tap to open

### When App is Closed:
- Notification appears in notification tray
- Tapping opens the app

### When App is in Background:
- Notification appears in notification tray
- Tapping brings app to foreground

---

## 🐛 Troubleshooting:

### No Notification Received?
1. Check internet connection
2. Verify app is installed from the APK you just built
3. Check notification permissions are granted
4. Try restarting the app
5. Try sending again from Firebase Console

### Can't Find Messaging in Firebase?
- Look under **"Engage"** menu
- Or search for "Messaging" in Firebase Console
- Or go directly to: `https://console.firebase.google.com/project/YOUR_PROJECT_ID/messaging`

---

## 📊 Testing Checklist:

- [ ] App installed on phone
- [ ] App opened at least once
- [ ] Notification permissions granted
- [ ] Internet connection active
- [ ] Firebase Console opened
- [ ] Test notification sent
- [ ] Notification received ✅

---

## 🎉 Success!

Once you receive the notification, your Firebase push notification system is working perfectly!

**You can now:**
- Send notifications when orders are ready
- Send payment reminders
- Send appointment reminders
- Send order status updates

All automatically from your app! 🚀
