# Quick Reference Card

## 🚀 Getting Started (5 Minutes)

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Add Your API Key
Edit `.env`:
```env
OPENROUTER_API_KEY=sk-or-v1-your-key-here
```

### 3. Configure GitHub
Edit `lib/core/services/app_update_service.dart` (lines 11-12):
```dart
static const String githubOwner = 'YOUR_GITHUB_USERNAME';
static const String githubRepo = 'tailor-assistant';
```

### 4. Build & Run
```bash
flutter run
```

---

## 📱 AI Features Access

### From Home Screen
- Tap "Fashion Advisor" card
- Tap "Funny Critique" card  
- Tap "Copywriter" card

### From Settings
- Settings → AI Fashion Advisor
- Settings → AI Funny Critique
- Settings → AI Copywriter

### Direct Routes
- `/ai-fashion-advisor`
- `/ai-funny-critique`
- `/ai-copywriter`

---

## 🔄 Releasing Updates

### Quick Process
```bash
# 1. Update version
# Edit pubspec.yaml: version: 1.1.0+2

# 2. Build
flutter build apk --release

# 3. Create GitHub Release
# - Tag: v1.1.0
# - Upload: build/app/outputs/flutter-apk/app-release.apk
# - Write release notes
# - Publish

# Done! Users will see update automatically
```

---

## 🎯 Key Files

### Configuration
- `.env` - API keys
- `pubspec.yaml` - Version number
- `lib/core/services/app_update_service.dart` - GitHub config

### AI Features
- `lib/core/services/ai_fashion_service.dart` - AI logic
- `lib/features/ai_features/presentation/` - UI screens

### Updates
- `lib/core/services/app_update_service.dart` - Update logic
- `lib/features/updates/presentation/` - Update UI

### Android
- `android/app/src/main/AndroidManifest.xml` - Permissions
- `android/app/src/main/res/xml/file_paths.xml` - File access

---

## 🔧 Common Commands

### Development
```bash
flutter run                    # Run app
flutter build apk             # Build debug APK
flutter build apk --release   # Build release APK
flutter clean                 # Clean build
flutter pub get               # Install dependencies
```

### Testing
```bash
flutter test                  # Run tests
flutter analyze               # Check for issues
```

### Version Management
```bash
# Check current version
grep "version:" pubspec.yaml

# Update version (manual edit)
# pubspec.yaml: version: X.Y.Z+BUILD
```

---

## 📊 Version Numbers

### Format
```
MAJOR.MINOR.PATCH+BUILD
  1  .  0  .  0  + 1
```

### When to Increment
- **MAJOR (1.0.0)** - Breaking changes
- **MINOR (0.1.0)** - New features
- **PATCH (0.0.1)** - Bug fixes
- **BUILD (+1)** - Every build

### Examples
```
1.0.0+1  →  Initial release
1.0.1+2  →  Bug fix
1.1.0+3  →  New feature
2.0.0+4  →  Major update
```

---

## 🎨 AI Features Quick Guide

### Fashion Advisor
**Color Matching:**
- Input: "Navy Blue"
- Output: 5 matching colors with explanations

**Palette Generator:**
- Input: "Wedding" + "Summer"
- Output: 5-color palette with hex codes

**Problem Solver:**
- Input: "Fabric puckering at seams"
- Output: Step-by-step solution

**Style Explainer:**
- Input: "Bohemian"
- Output: Simple explanation + tips

### Funny Critique
- Input: Job description
- Output: Funny rating + 3 witty comments

### Copywriter
- Auto-generates daily
- Adapts to seasons/holidays
- Includes shop info
- Copy to clipboard

---

## 🔄 Update System Quick Guide

### Automatic (Default)
- Checks once per day on app start
- Shows dialog if update available
- User can update, skip, or postpone

### Manual (Settings)
- Settings → App Updates
- Click "Check for Updates"
- See current version + status

### User Options
- **Update Now** - Downloads & installs
- **Later** - Closes dialog, checks tomorrow
- **Skip this version** - Never shows again

---

## 🐛 Troubleshooting

### AI Features Not Working
```
1. Check .env has OPENROUTER_API_KEY
2. Verify API key is valid
3. Check internet connection
4. Try Settings → AI Configuration → Test Key
```

### Update Check Fails
```
1. Check internet connection
2. Verify GitHub username/repo in code
3. Ensure repository is public
4. Check if release exists with APK
```

### Build Fails
```
1. Run: flutter clean
2. Run: flutter pub get
3. Try: flutter build apk
4. Check error messages
```

### APK Won't Install
```
1. Enable "Install from Unknown Sources"
2. Check storage space
3. Verify APK is not corrupted
4. Try re-downloading
```

---

## 📞 Support Checklist

When users report issues:

- [ ] What version are they on? (Settings → App Updates)
- [ ] What's the exact error message?
- [ ] Can they reproduce it?
- [ ] Have they tried restarting the app?
- [ ] Is their internet working?
- [ ] Do they have enough storage?

---

## 🎯 Daily Operations

### Morning Routine
1. Check for user feedback
2. Monitor crash reports (if enabled)
3. Review AI usage stats

### Weekly Tasks
1. Check for dependency updates
2. Review GitHub issues
3. Plan next features

### Monthly Tasks
1. Release update (if needed)
2. Review analytics
3. Update documentation

---

## 💰 Cost Breakdown

### Free Forever
- ✅ GitHub Releases (hosting)
- ✅ GitHub repository
- ✅ Supabase (free tier)
- ✅ Firebase (free tier)

### Paid (Optional)
- 💵 OpenRouter API (pay per use)
- 💵 Domain name (if custom)
- 💵 Premium support (if needed)

**Estimated Monthly Cost:** $0-10
(Depends on AI usage)

---

## 🔐 Security Checklist

- [ ] .env not committed to git
- [ ] API keys kept secret
- [ ] APK signed with keystore
- [ ] Keystore backed up safely
- [ ] Permissions documented
- [ ] User data encrypted

---

## 📚 Documentation Files

1. **QUICK_REFERENCE.md** (this file) - Quick lookup
2. **QUICK_UPDATE_SETUP.md** - Setup guide
3. **UPDATE_SYSTEM_GUIDE.md** - Complete update docs
4. **VERSION_HISTORY.md** - Version tracking
5. **IMPLEMENTATION_SUMMARY.md** - Technical details

---

## 🎉 Success Indicators

### You're Ready When:
- ✅ App builds without errors
- ✅ All AI features work
- ✅ Update check works
- ✅ First GitHub release created
- ✅ Tested on real device
- ✅ Documentation reviewed

### You're Successful When:
- 🎯 Users love AI features
- 🎯 Updates install smoothly
- 🎯 No critical bugs
- 🎯 Positive feedback
- 🎯 Growing user base

---

**Keep this file handy for quick reference!**

Last Updated: November 30, 2024
