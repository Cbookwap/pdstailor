# System Architecture

## 📐 Overall Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                      TAILOR ASSISTANT APP                    │
├─────────────────────────────────────────────────────────────┤
│                                                               │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │   AI         │  │   Update     │  │   Core       │      │
│  │   Features   │  │   System     │  │   Business   │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
│         │                 │                  │               │
│         ▼                 ▼                  ▼               │
│  ┌──────────────────────────────────────────────────┐      │
│  │            Riverpod State Management              │      │
│  └──────────────────────────────────────────────────┘      │
│         │                 │                  │               │
│         ▼                 ▼                  ▼               │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │  OpenRouter  │  │   GitHub     │  │  Supabase    │      │
│  │     API      │  │   Releases   │  │   Backend    │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
│                                                               │
└─────────────────────────────────────────────────────────────┘
```

## 🎨 AI Features Flow

```
User Input
    │
    ▼
┌─────────────────────┐
│  AI Feature Screen  │
│  - Fashion Advisor  │
│  - Funny Critique   │
│  - Copywriter       │
└─────────────────────┘
    │
    ▼
┌─────────────────────┐
│ AI Fashion Service  │
│  - Build prompt     │
│  - Add context      │
│  - Format request   │
└─────────────────────┘
    │
    ▼
┌─────────────────────┐
│  Get API Key        │
│  1. Check .env      │ ← Priority 1
│  2. Check settings  │ ← Priority 2
│  3. Use fallback    │ ← Priority 3
└─────────────────────┘
    │
    ▼
┌─────────────────────┐
│  OpenRouter API     │
│  - Send request     │
│  - Get response     │
│  - Parse result     │
└─────────────────────┘
    │
    ▼
┌─────────────────────┐
│  Display Result     │
│  - Format text      │
│  - Show UI          │
│  - Enable copy      │
└─────────────────────┘
```

## 🔄 Update System Flow

```
App Startup
    │
    ▼
┌─────────────────────┐
│   Splash Screen     │
│   (3 seconds)       │
└─────────────────────┘
    │
    ▼
┌─────────────────────┐
│  Should Check?      │
│  (Once per day)     │
└─────────────────────┘
    │
    ├─ No ──────────────────────────┐
    │                                │
    ▼                                │
┌─────────────────────┐             │
│  Check GitHub API   │             │
│  for latest release │             │
└─────────────────────┘             │
    │                                │
    ▼                                │
┌─────────────────────┐             │
│  Compare Versions   │             │
│  Current vs Latest  │             │
└─────────────────────┘             │
    │                                │
    ├─ Same ─────────────────────┐  │
    │                             │  │
    ▼                             │  │
┌─────────────────────┐          │  │
│  New Version?       │          │  │
└─────────────────────┘          │  │
    │                             │  │
    ├─ Skipped ──────────────┐   │  │
    │                         │   │  │
    ▼                         │   │  │
┌─────────────────────┐      │   │  │
│  Show Update Dialog │      │   │  │
└─────────────────────┘      │   │  │
    │                         │   │  │
    ▼                         │   │  │
┌─────────────────────┐      │   │  │
│  User Choice:       │      │   │  │
│  - Update Now       │──┐   │   │  │
│  - Later            │──┼───┼───┼──┤
│  - Skip Version     │──┼───┘   │  │
└─────────────────────┘  │       │  │
    │                     │       │  │
    ▼                     │       │  │
┌─────────────────────┐  │       │  │
│  Download APK       │  │       │  │
│  (with progress)    │  │       │  │
└─────────────────────┘  │       │  │
    │                     │       │  │
    ▼                     │       │  │
┌─────────────────────┐  │       │  │
│  Open Installer     │  │       │  │
└─────────────────────┘  │       │  │
    │                     │       │  │
    ▼                     │       │  │
┌─────────────────────┐  │       │  │
│  User Confirms      │  │       │  │
└─────────────────────┘  │       │  │
    │                     │       │  │
    ▼                     │       │  │
┌─────────────────────┐  │       │  │
│  App Restarts       │  │       │  │
│  (New Version)      │  │       │  │
└─────────────────────┘  │       │  │
                          │       │  │
                          ▼       ▼  ▼
                    ┌─────────────────┐
                    │  Continue Using │
                    │      App        │
                    └─────────────────┘
```

## 🗂️ Data Flow

```
┌─────────────────────────────────────────────────────────┐
│                      USER DEVICE                         │
├─────────────────────────────────────────────────────────┤
│                                                           │
│  ┌──────────────────────────────────────────────────┐  │
│  │              Flutter Application                  │  │
│  │                                                    │  │
│  │  ┌──────────────┐         ┌──────────────┐      │  │
│  │  │     UI       │◄────────┤   Riverpod   │      │  │
│  │  │   Screens    │────────►│   Providers  │      │  │
│  │  └──────────────┘         └──────────────┘      │  │
│  │         │                         │               │  │
│  │         ▼                         ▼               │  │
│  │  ┌──────────────┐         ┌──────────────┐      │  │
│  │  │   Services   │         │     Hive     │      │  │
│  │  │  - AI        │         │   Storage    │      │  │
│  │  │  - Update    │         │  (Local DB)  │      │  │
│  │  └──────────────┘         └──────────────┘      │  │
│  │         │                                         │  │
│  └─────────┼─────────────────────────────────────────┘  │
│            │                                             │
└────────────┼─────────────────────────────────────────────┘
             │
             ▼
    ┌────────────────┐
    │   INTERNET     │
    └────────────────┘
             │
    ┌────────┴────────┐
    │                 │
    ▼                 ▼
┌──────────┐    ┌──────────┐
│ GitHub   │    │OpenRouter│
│ Releases │    │   API    │
│          │    │          │
│ - APKs   │    │ - AI     │
│ - Notes  │    │ - Models │
└──────────┘    └──────────┘
```

## 🏗️ Project Structure

```
tailor_assistant/
│
├── lib/
│   ├── core/
│   │   ├── services/
│   │   │   ├── ai_quote_service.dart          ← Dashboard quotes
│   │   │   ├── ai_fashion_service.dart        ← AI features
│   │   │   └── app_update_service.dart        ← Update logic
│   │   ├── theme/
│   │   │   └── app_colors.dart
│   │   └── router.dart                        ← Navigation
│   │
│   ├── features/
│   │   ├── ai_features/
│   │   │   └── presentation/
│   │   │       ├── ai_fashion_advisor_screen.dart
│   │   │       ├── ai_funny_critique_screen.dart
│   │   │       └── ai_copywriter_screen.dart
│   │   │
│   │   ├── updates/
│   │   │   └── presentation/
│   │   │       ├── update_dialog.dart
│   │   │       ├── app_update_screen.dart
│   │   │       └── providers/
│   │   │           └── update_provider.dart
│   │   │
│   │   ├── dashboard/
│   │   ├── customer/
│   │   ├── jobs/
│   │   ├── settings/
│   │   └── ... (other features)
│   │
│   └── main.dart
│
├── android/
│   └── app/
│       └── src/
│           └── main/
│               ├── AndroidManifest.xml        ← Permissions
│               └── res/
│                   └── xml/
│                       └── file_paths.xml     ← File access
│
├── .env                                       ← API keys
├── .env.example                               ← Template
├── pubspec.yaml                               ← Dependencies
│
└── Documentation/
    ├── QUICK_REFERENCE.md
    ├── QUICK_UPDATE_SETUP.md
    ├── UPDATE_SYSTEM_GUIDE.md
    ├── VERSION_HISTORY.md
    ├── IMPLEMENTATION_SUMMARY.md
    └── SYSTEM_ARCHITECTURE.md (this file)
```

## 🔐 Security Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    SECURITY LAYERS                       │
├─────────────────────────────────────────────────────────┤
│                                                           │
│  Layer 1: Environment Variables                          │
│  ┌─────────────────────────────────────────────────┐   │
│  │  .env file (not in git)                          │   │
│  │  - OPENROUTER_API_KEY                            │   │
│  │  - SUPABASE credentials                          │   │
│  └─────────────────────────────────────────────────┘   │
│                        │                                  │
│                        ▼                                  │
│  Layer 2: Runtime Configuration                          │
│  ┌─────────────────────────────────────────────────┐   │
│  │  App Settings (Hive)                             │   │
│  │  - User preferences                              │   │
│  │  - Optional API keys                             │   │
│  └─────────────────────────────────────────────────┘   │
│                        │                                  │
│                        ▼                                  │
│  Layer 3: Network Security                               │
│  ┌─────────────────────────────────────────────────┐   │
│  │  HTTPS Only                                      │   │
│  │  - All API calls encrypted                       │   │
│  │  - Certificate validation                        │   │
│  └─────────────────────────────────────────────────┘   │
│                        │                                  │
│                        ▼                                  │
│  Layer 4: File Security                                  │
│  ┌─────────────────────────────────────────────────┐   │
│  │  FileProvider                                    │   │
│  │  - Scoped file access                            │   │
│  │  - Permission checks                             │   │
│  └─────────────────────────────────────────────────┘   │
│                        │                                  │
│                        ▼                                  │
│  Layer 5: APK Signing                                    │
│  ┌─────────────────────────────────────────────────┐   │
│  │  Keystore                                        │   │
│  │  - Signed releases                               │   │
│  │  - Verified updates                              │   │
│  └─────────────────────────────────────────────────┘   │
│                                                           │
└─────────────────────────────────────────────────────────┘
```

## 🎯 State Management

```
┌─────────────────────────────────────────────────────────┐
│                  RIVERPOD PROVIDERS                      │
├─────────────────────────────────────────────────────────┤
│                                                           │
│  ┌──────────────────────────────────────────────────┐  │
│  │  updateCheckProvider (FutureProvider)             │  │
│  │  - Checks for updates automatically               │  │
│  │  - Runs once per day                              │  │
│  │  - Returns UpdateInfo or null                     │  │
│  └──────────────────────────────────────────────────┘  │
│                        │                                  │
│                        ▼                                  │
│  ┌──────────────────────────────────────────────────┐  │
│  │  manualUpdateCheckProvider (FutureProvider)       │  │
│  │  - Manual update check                            │  │
│  │  - Used in settings screen                        │  │
│  │  - Auto-dispose after use                         │  │
│  └──────────────────────────────────────────────────┘  │
│                        │                                  │
│                        ▼                                  │
│  ┌──────────────────────────────────────────────────┐  │
│  │  updateServiceProvider (Provider)                 │  │
│  │  - Singleton service instance                     │  │
│  │  - Shared across app                              │  │
│  └──────────────────────────────────────────────────┘  │
│                                                           │
└─────────────────────────────────────────────────────────┘
```

## 📦 Dependencies Graph

```
┌─────────────────────────────────────────────────────────┐
│                    DEPENDENCIES                          │
├─────────────────────────────────────────────────────────┤
│                                                           │
│  Core Flutter                                            │
│  ├── flutter                                             │
│  └── dart                                                │
│                                                           │
│  State Management                                        │
│  ├── riverpod                                            │
│  └── flutter_riverpod                                    │
│                                                           │
│  Storage                                                 │
│  ├── hive                                                │
│  ├── hive_flutter                                        │
│  └── path_provider                                       │
│                                                           │
│  Networking                                              │
│  ├── http                                                │
│  ├── dio                                                 │
│  └── supabase_flutter                                    │
│                                                           │
│  AI Features                                             │
│  └── (uses http for OpenRouter API)                     │
│                                                           │
│  Update System                                           │
│  ├── package_info_plus                                   │
│  ├── dio                                                 │
│  ├── open_file                                           │
│  └── permission_handler                                  │
│                                                           │
│  UI/UX                                                   │
│  ├── go_router                                           │
│  ├── google_fonts                                        │
│  ├── intl                                                │
│  └── flutter_staggered_grid_view                        │
│                                                           │
│  Firebase                                                │
│  ├── firebase_core                                       │
│  ├── firebase_messaging                                  │
│  ├── firebase_analytics                                  │
│  └── firebase_crashlytics                                │
│                                                           │
└─────────────────────────────────────────────────────────┘
```

## 🌐 API Integration

```
┌─────────────────────────────────────────────────────────┐
│                   EXTERNAL APIS                          │
├─────────────────────────────────────────────────────────┤
│                                                           │
│  OpenRouter API                                          │
│  ┌─────────────────────────────────────────────────┐   │
│  │  Endpoint: https://openrouter.ai/api/v1/...     │   │
│  │  Method: POST                                    │   │
│  │  Auth: Bearer token                              │   │
│  │  Model: meta-llama/llama-3.2-3b-instruct:free   │   │
│  │                                                   │   │
│  │  Used For:                                       │   │
│  │  - Daily prayers                                 │   │
│  │  - Business tips                                 │   │
│  │  - Fashion advice                                │   │
│  │  - Funny critiques                               │   │
│  │  - Social media copy                             │   │
│  └─────────────────────────────────────────────────┘   │
│                                                           │
│  GitHub API                                              │
│  ┌─────────────────────────────────────────────────┐   │
│  │  Endpoint: https://api.github.com/repos/...     │   │
│  │  Method: GET                                     │   │
│  │  Auth: None (public repos)                       │   │
│  │                                                   │   │
│  │  Used For:                                       │   │
│  │  - Fetch latest release                          │   │
│  │  - Get version info                              │   │
│  │  - Download APK                                  │   │
│  │  - Read release notes                            │   │
│  └─────────────────────────────────────────────────┘   │
│                                                           │
│  Supabase API                                            │
│  ┌─────────────────────────────────────────────────┐   │
│  │  Endpoint: https://[project].supabase.co        │   │
│  │  Auth: API key + JWT                             │   │
│  │                                                   │   │
│  │  Used For:                                       │   │
│  │  - User authentication                           │   │
│  │  - Data storage                                  │   │
│  │  - Real-time sync                                │   │
│  └─────────────────────────────────────────────────┘   │
│                                                           │
└─────────────────────────────────────────────────────────┘
```

## 🔄 Release Workflow

```
Developer                GitHub                  Users
    │                       │                       │
    │  1. Update version    │                       │
    │  2. Build APK         │                       │
    │─────────────────────►│                       │
    │  3. Create release    │                       │
    │  4. Upload APK        │                       │
    │  5. Publish           │                       │
    │                       │                       │
    │                       │  6. App checks        │
    │                       │◄──────────────────────│
    │                       │  7. Returns info      │
    │                       │──────────────────────►│
    │                       │                       │
    │                       │  8. User updates      │
    │                       │◄──────────────────────│
    │                       │  9. Downloads APK     │
    │                       │──────────────────────►│
    │                       │                       │
    │                       │  10. Installs         │
    │                       │                       │
    │                       │  11. App restarts     │
    │                       │                       │
    │  12. Monitor          │                       │
    │◄──────────────────────┼───────────────────────│
    │  13. Support          │                       │
    │                       │                       │
```

## 💾 Storage Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    LOCAL STORAGE                         │
├─────────────────────────────────────────────────────────┤
│                                                           │
│  Hive Boxes                                              │
│  ┌─────────────────────────────────────────────────┐   │
│  │  'settings'                                      │   │
│  │  - shopName                                      │   │
│  │  - shopAddress                                   │   │
│  │  - shopPhone                                     │   │
│  │  - openRouterApiKey (optional)                   │   │
│  └─────────────────────────────────────────────────┘   │
│                                                           │
│  ┌─────────────────────────────────────────────────┐   │
│  │  'app_settings'                                  │   │
│  │  - lastUpdateCheck                               │   │
│  │  - skippedVersion                                │   │
│  └─────────────────────────────────────────────────┘   │
│                                                           │
│  ┌─────────────────────────────────────────────────┐   │
│  │  'ai_copy'                                       │   │
│  │  - todaysCopy                                    │   │
│  │  - lastGeneratedDate                             │   │
│  └─────────────────────────────────────────────────┘   │
│                                                           │
│  File System                                             │
│  ┌─────────────────────────────────────────────────┐   │
│  │  External Storage                                │   │
│  │  - Downloaded APKs                               │   │
│  │  - Temporary files                               │   │
│  └─────────────────────────────────────────────────┘   │
│                                                           │
└─────────────────────────────────────────────────────────┘
```

## 🎨 UI Component Hierarchy

```
MaterialApp
│
├── GoRouter
│   │
│   ├── SplashScreen
│   │   └── (checks for updates)
│   │
│   ├── DashboardScreen (Shell)
│   │   │
│   │   ├── HomeScreen
│   │   │   ├── QuotesCarousel (AI quotes)
│   │   │   ├── Stats Cards
│   │   │   ├── Quick Actions
│   │   │   └── AI Tools Cards ← NEW
│   │   │
│   │   ├── SettingsScreen
│   │   │   ├── Shop Branding
│   │   │   ├── AI Configuration
│   │   │   ├── AI Features ← NEW
│   │   │   │   ├── Fashion Advisor
│   │   │   │   ├── Funny Critique
│   │   │   │   └── Copywriter
│   │   │   └── App Updates ← NEW
│   │   │
│   │   └── ... (other screens)
│   │
│   ├── AIFashionAdvisorScreen ← NEW
│   │   ├── TabBar (4 tabs)
│   │   ├── Color Matching Tab
│   │   ├── Palette Tab
│   │   ├── Problems Tab
│   │   └── Styles Tab
│   │
│   ├── AIFunnyCritiqueScreen ← NEW
│   │   ├── Input Section
│   │   ├── Rating Card
│   │   └── Comments List
│   │
│   ├── AICopywriterScreen ← NEW
│   │   ├── Header Card
│   │   ├── Copy Display
│   │   └── Action Buttons
│   │
│   └── AppUpdateScreen ← NEW
│       ├── Version Info
│       ├── Check Button
│       └── Status Card
│
└── Dialogs
    └── UpdateDialog ← NEW
        ├── Version Info
        ├── Release Notes
        ├── Progress Bar
        └── Action Buttons
```

---

## 📊 Performance Considerations

### Optimization Strategies

1. **Lazy Loading**
   - AI features load on demand
   - Update checks run in background
   - Images cached locally

2. **Caching**
   - Daily AI copy cached
   - Update check cached (24h)
   - API responses cached when possible

3. **Async Operations**
   - All network calls async
   - UI never blocks
   - Progress indicators shown

4. **Memory Management**
   - Dispose controllers properly
   - Clear caches when needed
   - Limit stored data

---

**This architecture is designed for:**
- ✅ Scalability
- ✅ Maintainability
- ✅ Performance
- ✅ Security
- ✅ User Experience

Last Updated: November 30, 2024
