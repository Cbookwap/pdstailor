# App Branding & Logo Guide

## ✅ What's Been Set Up

### 1. App Logo (Developer Logo)
- **Location**: `assets/images/app_logo.png`
- **Used For**:
  - ✅ Splash screen (when app starts)
  - ✅ App icon on phone home screen (Android & iOS)
  - ✅ App launcher icon (replaces Flutter 'F' logo)

### 2. Tailor's Shop Logo (User-Configurable)
- **Location**: Settings → Shop Branding (future feature)
- **Used For**:
  - Receipts/Invoices
  - Portfolio watermark
  - Customer-facing documents
  - Shop profile

---

## Logo Hierarchy

```
┌─────────────────────────────────────┐
│ YOUR LOGO (PDSTailor Assistant)     │
│ - Splash Screen                     │
│ - App Icon on Phone                 │
│ - Cannot be changed by tailors      │
└─────────────────────────────────────┘
              ↓
┌─────────────────────────────────────┐
│ TAILOR'S SHOP LOGO                  │
│ - Receipts/Invoices                 │
│ - Portfolio                         │
│ - Customer documents                │
│ - Configurable in Settings          │
└─────────────────────────────────────┘
```

---

## What Changed

### Before:
- ❌ Flutter 'F' logo on phone
- ❌ Generic icon on splash screen

### After:
- ✅ Your PDSTailor logo on phone home screen
- ✅ Your logo on splash screen with animation
- ✅ Professional branding

---

## Files Modified

1. **`pubspec.yaml`**
   - Added `assets/images/` folder
   - Added `flutter_launcher_icons` package
   - Configured icon generation

2. **`lib/features/onboarding/presentation/splash_screen.dart`**
   - Replaced generic icon with your logo
   - Added rounded corners and shadow
   - Maintained animations

3. **`assets/images/app_logo.png`**
   - Your logo copied from `C:\projects\tailor\pdstailorassistant.png`

4. **Android & iOS Icons**
   - Generated automatically in:
     - `android/app/src/main/res/mipmap-*/`
     - `ios/Runner/Assets.xcassets/AppIcon.appiconset/`

---

## Testing

Run the app to see your logo:

```bash
flutter run
```

You should see:
1. ✅ Your logo on splash screen (animated)
2. ✅ Your logo as app icon on phone (after installation)

---

## For Production

When building the app for distribution:

```bash
# Android
flutter build apk --release

# iOS
flutter build ios --release
```

The app icon will automatically be included in the build.

---

## Notes

- **Your logo** = Developer branding (cannot be changed by users)
- **Tailor's logo** = Shop branding (configurable in Settings)
- Both serve different purposes
- Your logo establishes the app identity
- Tailor's logo personalizes their business documents

---

## Future Enhancement

Add shop logo upload feature in Settings:
- Upload shop logo
- Use in receipts/invoices
- Display on customer portal
- Watermark on portfolio items
