# Quick Update System Setup

## ✅ What's Already Done
- ✅ Update service created
- ✅ Update UI components built
- ✅ Android permissions configured
- ✅ Automatic update checking on app start
- ✅ Manual update check in settings
- ✅ Dependencies added to pubspec.yaml

## 🔧 What You Need To Do

### 1. Install Dependencies (5 minutes)
```bash
flutter pub get
```

### 2. Configure GitHub Repository (2 minutes)

Your repository is already configured:
```dart
static const String githubOwner = 'Cbookwap';  // ✅ Already set
static const String githubRepo = 'pdstailor';   // ✅ Already set
```

**⚠️ IMPORTANT: Private Repository Setup**

Since your repo is **private**, you need to add a GitHub Personal Access Token:

**Option A: Make Repository Public (Recommended - Easier)**
- Go to GitHub → Repository Settings → Change visibility → Public
- No token needed!
- Your API keys are safe (they're in `.env`, not in git)

**Option B: Keep Private (Requires Token)**
1. Create Personal Access Token on GitHub
2. Add to `lib/core/services/app_update_service.dart`:
   ```dart
   static const String githubToken = 'ghp_your_token_here';
   ```

📖 **See `PRIVATE_REPO_SETUP.md` for detailed instructions**

### 3. Add Your OpenRouter API Key (1 minute)

Open `.env` file and add:
```env
OPENROUTER_API_KEY=sk-or-v1-your-actual-key-here
```

### 4. Build and Test (10 minutes)

```bash
# Clean build
flutter clean

# Build APK
flutter build apk --release

# APK location:
# build/app/outputs/flutter-apk/app-release.apk
```

### 5. Create First GitHub Release (5 minutes)

1. Go to your GitHub repository
2. Click "Releases" → "Create a new release"
3. Fill in:
   - **Tag:** `v1.0.0`
   - **Title:** `Version 1.0.0 - Initial Release`
   - **Description:**
     ```markdown
     ## What's New
     - AI Fashion Advisor
     - AI Funny Critique
     - AI Copywriter
     - In-app update system
     ```
4. Upload `app-release.apk` (rename to `tailor-assistant-v1.0.0.apk`)
5. Click "Publish release"

### 6. Test Update System (5 minutes)

1. Install the APK on a test device
2. Open the app
3. Go to Settings → App Updates
4. Click "Check for Updates"
5. Should show "You're up to date!"

## 📱 For Future Updates

### When You Want to Release a New Version:

1. **Update version in `pubspec.yaml`:**
   ```yaml
   version: 1.1.0+2  # Increment this
   ```

2. **Build APK:**
   ```bash
   flutter build apk --release
   ```

3. **Create GitHub Release:**
   - Tag: `v1.1.0`
   - Upload new APK
   - Write release notes

4. **Users will automatically see update dialog** when they open the app!

## 🎯 Key Features

### Automatic Updates
- App checks for updates once per day on startup
- Update dialog appears automatically if new version available
- Users can update with one tap

### Manual Updates
- Settings → App Updates
- Check anytime
- See current version and release notes

### User Control
- Users can click "Later" to postpone
- Users can "Skip this version" permanently
- No forced updates (unless you implement it)

## 💰 Cost
**$0.00** - GitHub Releases are completely free!

## 🔒 Security Notes

1. **Keep your keystore safe** - Used to sign APKs
2. **GitHub repo can be public** - Releases are public anyway
3. **Users need to enable "Install from Unknown Sources"** - Normal for non-Play Store apps

## 🐛 Troubleshooting

### "Could not check for updates"
- Check internet connection
- Verify GitHub username/repo in code
- Make sure repository is public

### "Download failed"
- Check storage permissions
- Ensure device has enough space
- Verify APK is attached to release

### Update dialog doesn't appear
- Wait 24 hours between checks
- Or use manual check in Settings
- Clear app data to reset

## 📞 Need Help?

Check the full guide: `UPDATE_SYSTEM_GUIDE.md`

---

**Total Setup Time: ~30 minutes**

Once set up, releasing updates takes only 5 minutes! 🚀
