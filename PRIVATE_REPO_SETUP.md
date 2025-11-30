# Private Repository Setup Guide

## 🔒 Using Private GitHub Repository for Updates

If your GitHub repository is **private**, you need to authenticate API requests using a Personal Access Token.

---

## ⚠️ Important Security Note

**GitHub Personal Access Tokens are sensitive!**
- They grant access to your private repositories
- Never commit them to your code
- Consider using environment variables or secure storage
- Rotate tokens periodically

---

## 📋 Step-by-Step Setup

### Step 1: Create Personal Access Token

1. **Go to GitHub Settings**
   - Click your profile picture → Settings
   - Scroll down to "Developer settings" (bottom left)
   - Click "Personal access tokens" → "Tokens (classic)"

2. **Generate New Token**
   - Click "Generate new token (classic)"
   - Give it a descriptive name: `Tailor App Updates`
   - Set expiration: 
     - `No expiration` (easiest, but less secure)
     - `1 year` (recommended - set reminder to renew)

3. **Select Scopes**
   - ✅ Check `repo` (Full control of private repositories)
   - This is the only scope you need

4. **Generate and Copy**
   - Click "Generate token" at the bottom
   - **COPY THE TOKEN IMMEDIATELY** (you won't see it again!)
   - It looks like: `ghp_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx`

### Step 2: Add Token to Your Code

**Option A: Hardcode (Quick but less secure)**

Edit `lib/core/services/app_update_service.dart`:

```dart
// For PRIVATE repositories only - leave empty for public repos
static const String githubToken = 'ghp_your_token_here'; // ← Paste your token
```

**Option B: Use Environment Variable (More secure)**

1. Add to `.env`:
```env
GITHUB_TOKEN=ghp_your_token_here
```

2. Update `lib/core/services/app_update_service.dart`:
```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppUpdateService {
  // ... existing code ...
  
  static String get githubToken => dotenv.env['GITHUB_TOKEN'] ?? '';
```

### Step 3: Test the Setup

1. **Build and run the app:**
   ```bash
   flutter run
   ```

2. **Check for updates:**
   - Go to Settings → App Updates
   - Click "Check for Updates"
   - Should work without errors

3. **If you get errors:**
   - Check token is correct
   - Verify token has `repo` scope
   - Ensure repository name is correct
   - Check token hasn't expired

---

## 🔄 Complete Configuration Example

### Your `app_update_service.dart` should look like:

```dart
class AppUpdateService {
  // Your GitHub repository details
  static const String githubOwner = 'Cbookwap';  // ✅ Already set
  static const String githubRepo = 'pdstailor';   // ✅ Already set
  static const String githubApiUrl =
      'https://api.github.com/repos/$githubOwner/$githubRepo/releases/latest';

  // For PRIVATE repositories - add your token here
  static const String githubToken = 'ghp_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx';
  
  // ... rest of the code
}
```

---

## 🎯 Creating Releases for Private Repos

The process is **exactly the same** as public repos:

1. **Build APK:**
   ```bash
   flutter build apk --release
   ```

2. **Create Release:**
   - Go to your private repo on GitHub
   - Releases → Create a new release
   - Tag: `v1.0.0`
   - Title: `Version 1.0.0 - Initial Release`
   - Upload APK
   - Publish

3. **Users get updates:**
   - App uses your token to access private releases
   - Downloads APK
   - Installs automatically

---

## 🔐 Security Best Practices

### DO ✅
- Store token in `.env` file
- Add `.env` to `.gitignore`
- Use tokens with minimal required scopes
- Set expiration dates on tokens
- Rotate tokens periodically
- Keep backup of token in secure location

### DON'T ❌
- Commit tokens to git
- Share tokens publicly
- Use tokens with unnecessary permissions
- Leave tokens without expiration
- Reuse tokens across multiple apps

---

## 🔄 Token Expiration Handling

### When Token Expires:

1. **Generate new token** (same process as above)
2. **Update the code** with new token
3. **Build new APK**
4. **Release update** with new token

### To Avoid Disruption:

- Set calendar reminder before expiration
- Generate new token a week early
- Test with new token before old expires
- Release update with new token

---

## 🆚 Public vs Private Repository

### Public Repository (Recommended)
**Pros:**
- ✅ No token needed
- ✅ Simpler setup
- ✅ No expiration issues
- ✅ Free and easy

**Cons:**
- ❌ Code is visible to everyone
- ❌ But API keys are safe (in .env)

### Private Repository
**Pros:**
- ✅ Code stays private
- ✅ More control

**Cons:**
- ❌ Requires token management
- ❌ Token can expire
- ❌ More complex setup
- ❌ Token is sensitive data

---

## 🐛 Troubleshooting

### Error: "Could not check for updates"

**Possible causes:**
1. Token is incorrect
2. Token has expired
3. Token doesn't have `repo` scope
4. Repository name is wrong
5. Internet connection issue

**Solutions:**
```bash
# Test token manually
curl -H "Authorization: token YOUR_TOKEN" \
  https://api.github.com/repos/Cbookwap/pdstailor/releases/latest

# Should return JSON with release info
# If error, token is invalid
```

### Error: "404 Not Found"

**Cause:** Repository name or owner is incorrect

**Solution:**
- Verify `githubOwner` = `Cbookwap`
- Verify `githubRepo` = `pdstailor`
- Check repository exists and is accessible

### Error: "401 Unauthorized"

**Cause:** Token is invalid or expired

**Solution:**
- Generate new token
- Update code with new token
- Rebuild app

---

## 📱 User Experience

**Good news:** Users don't need to know about tokens!

- They just see "Update Available"
- Click "Update Now"
- App downloads and installs
- Everything works seamlessly

The token is only used by the app to check for updates, not by users.

---

## 💡 Alternative: Make Releases Public

Even with a private repository, you can make **releases public**:

1. Go to repository Settings
2. Scroll to "Danger Zone"
3. This doesn't exist for releases specifically

**Actually, releases inherit repository visibility.**

So your options are:
1. **Keep repo private** → Use token (this guide)
2. **Make repo public** → No token needed (easier)

---

## 🎓 Recommended Approach

### For Most Users:
**Make repository public** - It's simpler and your sensitive data (API keys) is already protected by `.env`.

### If You Must Keep Private:
**Use environment variable** approach:
```dart
// In app_update_service.dart
static String get githubToken => dotenv.env['GITHUB_TOKEN'] ?? '';
```

This keeps the token out of your code and in `.env` where it belongs.

---

## ✅ Final Checklist

- [ ] Personal Access Token created
- [ ] Token has `repo` scope
- [ ] Token copied and saved securely
- [ ] Token added to code or `.env`
- [ ] `.env` in `.gitignore`
- [ ] App tested with token
- [ ] Update check works
- [ ] Calendar reminder set for token expiration

---

## 📞 Need Help?

If you're having issues:
1. Verify token is correct (copy-paste carefully)
2. Check token hasn't expired
3. Test token with curl command above
4. Consider making repo public (easier!)

---

**Remember:** The token is like a password - keep it safe!

**Last Updated:** November 30, 2024
