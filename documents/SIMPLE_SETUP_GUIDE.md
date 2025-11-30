# 🚀 Super Simple Setup Guide

## What You Need:

1. ✅ SQL script already created
2. ✅ Admin screen already created
3. ✅ Edge function code ready
4. ⏳ Just need to configure Firebase & Supabase

---

## 5 Simple Steps:

### 1️⃣ Run SQL (2 min)

**Supabase Dashboard → SQL Editor → New Query**

Copy & paste from: `supabase_fcm_tokens_table.sql`

Click **RUN** ✅

---

### 2️⃣ Download Firebase Key (2 min)

**Firebase Console → Settings → Service Accounts**

Click **"Generate new private key"** → Download JSON file

Open the JSON file, you'll need 3 things:
- `project_id`
- `private_key` 
- `client_email`

---

### 3️⃣ Deploy Function (3 min)

**Supabase Dashboard → Edge Functions → Create Function**

- Name: `send-push-notification`
- Copy code from: `supabase_edge_function_send_notification_v2.ts`
- Paste & Deploy

**Then add 3 secrets:**

Supabase → Settings → Edge Functions → Secrets

Add:
```
FIREBASE_PROJECT_ID = (from JSON)
FIREBASE_PRIVATE_KEY = (from JSON - full key with BEGIN/END)
FIREBASE_CLIENT_EMAIL = (from JSON)
```

---

### 4️⃣ Add Route (1 min)

Open `lib/core/router.dart`

Add at top:
```dart
import 'package:tailor_assistant/features/admin/presentation/send_notification_screen.dart';
```

Add in routes:
```dart
GoRoute(
  path: '/admin/send-notification',
  builder: (context, state) => const SendNotificationScreen(),
),
```

---

### 5️⃣ Build & Test (2 min)

```bash
flutter build apk --release
```

Install on phone → Settings → "Send Push Notification" → Test!

---

## ✅ That's It!

**Total time: 10 minutes**

Now you can send notifications from your app! 🎉

---

## 📝 Quick Reference:

**Files you need:**
- `supabase_fcm_tokens_table.sql` (for Step 1)
- `supabase_edge_function_send_notification_v2.ts` (for Step 3)

**Where to get Firebase JSON:**
Firebase Console → Settings → Service Accounts → Generate Key

**Where to add secrets:**
Supabase Dashboard → Settings → Edge Functions → Secrets

**Where to test:**
Your App → Settings → Send Push Notification

---

## 🎯 Result:

Send notifications to:
- ✅ All users
- ✅ Only tailors
- ✅ Only customers

From your phone, anytime! 🚀
