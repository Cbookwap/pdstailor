# In-App Update System Guide

## Overview
Your tailor assistant app now has a complete in-app update system that:
- ✅ Checks for updates automatically on app start (once per day)
- ✅ Downloads updates from GitHub Releases (FREE hosting)
- ✅ Installs updates in the background
- ✅ No need for users to visit websites or app stores
- ✅ Users can skip versions they don't want
- ✅ Beautiful UI with progress indicators

## How It Works

### 1. Version Control
The app uses semantic versioning (e.g., 1.0.0, 1.1.0, 2.0.0):
- **Major version** (1.x.x): Breaking changes
- **Minor version** (x.1.x): New features
- **Patch version** (x.x.1): Bug fixes

Current version is defined in `pubspec.yaml`:
```yaml
version: 1.0.0+1
```
- `1.0.0` = Version name (shown to users)
- `+1` = Build number (internal)

### 2. GitHub Releases Setup

#### Step 1: Update GitHub Repository Info
Edit `lib/core/services/app_update_service.dart`:
```dart
static const String githubOwner = 'YOUR_GITHUB_USERNAME';
static const String githubRepo = 'tailor-assistant';
```

Replace `YOUR_GITHUB_USERNAME` with your actual GitHub username.

#### Step 2: Create a GitHub Release

1. **Build your APK:**
   ```bash
   flutter build apk --release
   ```
   APK will be in: `build/app/outputs/flutter-apk/app-release.apk`

2. **Go to GitHub:**
   - Navigate to your repository
   - Click "Releases" → "Create a new release"

3. **Fill in release details:**
   - **Tag version:** `v1.0.0` (must start with 'v')
   - **Release title:** `Version 1.0.0 - Initial Release`
   - **Description:** Write what's new (release notes)
   ```markdown
   ## What's New in v1.0.0
   
   ### New Features
   - AI Fashion Advisor with color matching
   - AI Funny Critique for completed jobs
   - AI Copywriter for social media
   - In-app update system
   
   ### Improvements
   - Better performance
   - Bug fixes
   
   ### Installation
   Download and install the APK below.
   ```

4. **Upload APK:**
   - Drag and drop `app-release.apk` into the assets section
   - Rename it to something clear like: `tailor-assistant-v1.0.0.apk`

5. **Publish release**

### 3. Android Permissions

Add these permissions to `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- Existing permissions -->
    <uses-permission android:name="android.permission.INTERNET"/>
    
    <!-- Add these for updates -->
    <uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"/>
    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
    <uses-permission android:name="android.permission.REQUEST_INSTALL_PACKAGES"/>
    
    <!-- For Android 11+ -->
    <uses-permission android:name="android.permission.MANAGE_EXTERNAL_STORAGE"/>

    <application
        android:label="PDSTailor"
        android:name="${applicationName}"
        android:icon="@mipmap/ic_launcher"
        android:requestLegacyExternalStorage="true">
        
        <!-- Add this provider for file access -->
        <provider
            android:name="androidx.core.content.FileProvider"
            android:authorities="${applicationId}.fileprovider"
            android:exported="false"
            android:grantUriPermissions="true">
            <meta-data
                android:name="android.support.FILE_PROVIDER_PATHS"
                android:resource="@xml/file_paths" />
        </provider>
        
        <!-- Rest of your application config -->
    </application>
</manifest>
```

Create `android/app/src/main/res/xml/file_paths.xml`:
```xml
<?xml version="1.0" encoding="utf-8"?>
<paths>
    <external-path name="external_files" path="."/>
    <external-files-path name="external_files" path="."/>
    <cache-path name="cache" path="."/>
    <external-cache-path name="external_cache" path="."/>
</paths>
```

### 4. How Users Experience Updates

#### Automatic Check (Daily)
1. User opens the app
2. After 2 seconds, app checks GitHub for new version
3. If update available, dialog appears automatically
4. User can:
   - **Update Now**: Downloads and installs
   - **Later**: Closes dialog, will check again tomorrow
   - **Skip this version**: Won't show this version again

#### Manual Check (Anytime)
1. User goes to Settings → App Updates
2. Clicks "Check for Updates"
3. Sees current version and update status
4. Can manually trigger update

### 5. Update Flow

```
User Opens App
    ↓
Splash Screen (3 seconds)
    ↓
Check for Updates (Background)
    ↓
[If Update Available]
    ↓
Show Update Dialog
    ↓
User Clicks "Update Now"
    ↓
Download APK (with progress bar)
    ↓
Open APK Installer
    ↓
User Confirms Installation
    ↓
App Restarts with New Version
```

## Releasing New Versions

### Step-by-Step Process

1. **Update version in pubspec.yaml:**
   ```yaml
   version: 1.1.0+2  # Increment version and build number
   ```

2. **Update splash screen version display** (optional):
   Edit `lib/features/onboarding/presentation/splash_screen.dart`:
   ```dart
   const Text(
     'v1.1.0',  // Update this
     style: TextStyle(...)
   ),
   ```

3. **Build the APK:**
   ```bash
   flutter clean
   flutter build apk --release
   ```

4. **Test the APK:**
   - Install on a test device
   - Verify all features work
   - Check that version number is correct

5. **Create GitHub Release:**
   - Tag: `v1.1.0`
   - Title: `Version 1.1.0 - Feature Update`
   - Upload: `app-release.apk` (rename to `tailor-assistant-v1.1.0.apk`)
   - Write release notes

6. **Publish Release**

7. **Test Update Flow:**
   - Install old version on test device
   - Open app
   - Update dialog should appear
   - Test download and installation

## Version Naming Convention

### For Bug Fixes (Patch)
```
1.0.0 → 1.0.1
```
Example release notes:
```markdown
## Version 1.0.1 - Bug Fixes
- Fixed crash when uploading images
- Improved performance
- Minor UI tweaks
```

### For New Features (Minor)
```
1.0.1 → 1.1.0
```
Example release notes:
```markdown
## Version 1.1.0 - New Features
- Added AI Fashion Advisor
- New color palette generator
- Improved dashboard layout
```

### For Major Changes (Major)
```
1.1.0 → 2.0.0
```
Example release notes:
```markdown
## Version 2.0.0 - Major Update
- Complete UI redesign
- New customer portal
- Breaking changes to data structure
- Migration guide included
```

## Cost Analysis

### GitHub Releases (FREE)
- ✅ Unlimited releases
- ✅ Unlimited downloads
- ✅ 2GB file size limit per release
- ✅ No bandwidth charges
- ✅ Built-in version control

### Alternative Hosting (If Needed)
If you need more than GitHub offers:

1. **Firebase Hosting** (FREE tier)
   - 10GB storage
   - 360MB/day bandwidth
   - Good for small apps

2. **Cloudflare R2** (FREE tier)
   - 10GB storage
   - No egress fees
   - Very fast

3. **Your Own Server**
   - Full control
   - Costs vary

**Recommendation:** Stick with GitHub Releases - it's free, reliable, and perfect for this use case.

## Troubleshooting

### Update Check Fails
**Problem:** "Could not check for updates"
**Solutions:**
- Check internet connection
- Verify GitHub repository is public
- Check `githubOwner` and `githubRepo` in code
- Ensure release has an APK attached

### Download Fails
**Problem:** Download doesn't start or fails
**Solutions:**
- Check storage permissions
- Ensure device has enough space
- Check internet connection
- Verify APK URL is correct

### Installation Fails
**Problem:** APK won't install
**Solutions:**
- Enable "Install from Unknown Sources" in Android settings
- Check if APK is corrupted (re-download)
- Ensure APK is signed properly
- Check Android version compatibility

### Update Dialog Doesn't Appear
**Problem:** No update notification
**Solutions:**
- Check if 24 hours have passed since last check
- Verify version number is higher than current
- Check if version was skipped
- Clear app data and try again

## Security Considerations

1. **APK Signing:**
   - Always sign your APKs with the same keystore
   - Keep your keystore file safe and backed up
   - Never commit keystore to GitHub

2. **GitHub Repository:**
   - Keep repository public for releases
   - Or use GitHub Personal Access Token for private repos

3. **User Trust:**
   - Users must enable "Install from Unknown Sources"
   - Explain this is safe because it's your official app
   - Consider adding app signing verification

## Advanced Features (Future)

### Forced Updates
Add a minimum version check:
```dart
if (currentVersion < minimumRequiredVersion) {
  // Show non-dismissible update dialog
  // Block app usage until updated
}
```

### Delta Updates
Only download changed files instead of full APK:
- Reduces download size
- Faster updates
- More complex implementation

### Rollback Support
Allow users to downgrade if new version has issues:
- Keep previous APK versions
- Add "Rollback" option in settings

### Update Channels
Different update tracks:
- **Stable:** For all users
- **Beta:** For testers
- **Alpha:** For developers

## Testing Checklist

Before releasing an update:

- [ ] Version number incremented in pubspec.yaml
- [ ] APK builds successfully
- [ ] APK installs on test device
- [ ] All features work correctly
- [ ] No crashes or errors
- [ ] Update dialog appears correctly
- [ ] Download progress shows properly
- [ ] Installation completes successfully
- [ ] App opens after update
- [ ] Data persists after update
- [ ] Release notes are clear and accurate

## Support

If users have issues:
1. Check Settings → App Updates for current version
2. Try manual update check
3. Clear app cache
4. Reinstall app if necessary
5. Contact support with version number and error details

---

**Remember:** Always test updates on a separate device before releasing to all users!
