# Environment Configuration Guide

## Overview

The app now supports **two ways** to configure Supabase credentials:

1. **`.env` file** (for development/testing) - **Priority 1**
2. **Settings Page** (for production/end users) - **Fallback**

---

## For Development (You)

### Step 1: Add Your Credentials to `.env`

Open the `.env` file and add your Supabase credentials:

```env
# Supabase Configuration
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

### Step 2: Run the App

```bash
flutter run
```

The app will automatically:
- ✅ Load credentials from `.env` file
- ✅ Initialize Supabase on startup
- ✅ You can start testing immediately!

---

## For Production (Tailors)

### Before Distribution:

1. **Clear the `.env` file:**
   ```env
   # Supabase Configuration
   SUPABASE_URL=
   SUPABASE_ANON_KEY=
   ```

2. **Build the app:**
   ```bash
   flutter build apk --release
   # or
   flutter build appbundle --release
   ```

### Tailor Setup:

When tailors install the app:
1. They open the app
2. Go to **Settings → Database Settings**
3. Enter their own Supabase credentials
4. Click "Test Connection"
5. Click "Save Settings"
6. Restart the app

---

## How It Works

### Priority Order:

```
1. Check .env file
   ├─ If credentials exist and valid → Use them ✅
   └─ If empty or missing → Go to step 2

2. Check Settings Page (Hive storage)
   ├─ If credentials exist → Use them ✅
   └─ If empty → Show warning ⚠️
```

### Code Flow:

```dart
main.dart
  ↓
EnvConfig.initialize()
  ↓
1. Try to load .env file
   ├─ Success? → Use .env credentials
   └─ Fail? → Load from Settings (Hive)
  ↓
SupabaseService.initialize()
```

---

## Files Created

- ✅ `.env` - Your development credentials (gitignored)
- ✅ `.env.example` - Template for other developers
- ✅ `.gitignore` - Updated to exclude `.env`
- ✅ `lib/core/config/env_config.dart` - Configuration loader
- ✅ Updated `main.dart` - Auto-initialization
- ✅ Updated `pubspec.yaml` - Added flutter_dotenv

---

## Security Notes

- ✅ `.env` is in `.gitignore` - won't be committed to Git
- ✅ Never share your `.env` file
- ✅ Each tailor uses their own Supabase project
- ✅ Credentials are stored locally (Hive) for end users

---

## Testing

### Test with .env:
1. Add credentials to `.env`
2. Run `flutter run`
3. App should connect automatically

### Test without .env:
1. Clear `.env` file (leave empty)
2. Run `flutter run`
3. Go to Settings → Database Settings
4. Enter credentials manually
5. Save and restart

---

## Troubleshooting

### "No Supabase credentials found"
- Check if `.env` has valid credentials
- OR configure via Settings → Database Settings

### "Connection Failed"
- Verify Supabase URL format: `https://xyz.supabase.co`
- Verify anon key is correct (not service_role key)
- Check internet connection

### Changes not taking effect
- After updating `.env`, restart the app
- After updating Settings, restart the app

---

## Next Steps

**Now you can:**
1. Add your Supabase credentials to `.env`
2. Run the app and test all features
3. Before distributing, clear `.env` file
