# ✅ Changes Made

## 1. App Name Changed
- **From**: "PDSTailor Assistant"
- **To**: "PDSTailor"

**Files Updated:**
- `lib/main.dart` - App title
- `android/app/src/main/AndroidManifest.xml` - Android app label
- `lib/features/settings/presentation/settings_screen.dart` - About dialog

## 2. Developer Name Changed
- **From**: "Peculiar Couture"
- **To**: "Peculiar Digitals"

**Files Updated:**
- `lib/features/settings/presentation/settings_screen.dart` - About dialog

## 3. Dynamic Login Logo
- **Default**: Scissors icon (if no logo uploaded)
- **Dynamic**: Shows uploaded shop logo from Settings → Shop Branding

**How it works:**
- When admin uploads logo in Settings → Shop Branding
- Logo is saved to Hive storage with key `shopLogoPath`
- Login screen automatically displays the uploaded logo
- Falls back to scissors icon if no logo or if image fails to load

**Files Updated:**
- `lib/features/auth/presentation/login_screen.dart`

## 4. Fixed Routes
- Added FCM Token screen route: `/settings/fcm-token`
- Added Admin Notification route: `/admin/send-notification`

**Files Updated:**
- `lib/core/router.dart`

---

## 🎯 Result:

### App Name:
- Shows "PDSTailor" everywhere (not "PDSTailor Assistant")

### About Dialog:
- Application Name: "PDSTailor"
- Copyright: "© 2025 Peculiar Digitals"
- Developed by: "Peculiar Digitals"

### Login Screen:
- Default: Scissors icon
- After logo upload: Shows uploaded logo in circular frame with shadow
- Automatic fallback if image fails

---

## 📱 To Test Logo Feature:

1. Open app → Settings → Shop Branding
2. Upload shop logo
3. Go back to login screen (logout)
4. You should see your uploaded logo instead of scissors

---

**All changes complete! Ready to build when you say so.** ✅
