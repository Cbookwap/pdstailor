# 🔔 Admin Push Notification Setup (Updated - FCM V1 API)

## ✅ What Changed:
Using modern Firebase Cloud Messaging API (V1) instead of legacy API

---

## 📋 Setup Steps (10 minutes)

### Step 1: Run SQL Script (2 min)

1. Open Supabase Dashboard
2. Go to **SQL Editor**
3. Copy all code from `supabase_fcm_tokens_table.sql`
4. Paste and click **"Run"**

✅ Creates database tables

---

### Step 2: Get Firebase Service Account (3 min)

1. Go to Firebase Console: https://console.firebase.google.com
2. Select your project (PDSTailor)
3. Click **Settings** (gear icon) → **Project settings**
4. Go to **Service accounts** tab
5. Click **"Generate new private key"**
6. Click **"Generate key"**
7. A JSON file downloads (e.g., `pdstailor-firebase-adminsdk-xxxxx.json`)

**Open the JSON file and note these 3 values:**
- `project_id` (e.g., "pdstailor")
- `private_key` (long text starting with "-----BEGIN PRIVATE KEY-----")
- `client_email` (e.g., "firebase-adminsdk-xxxxx@pdstailor.iam.gserviceaccount.com")

---

### Step 3: Deploy Edge Function (5 min)

#### Using Supabase Dashboard:

1. Go to Supabase Dashboard → **Edge Functions**
2. Click **"Create a new function"**
3. Name: `send-push-notification`
4. Copy **ALL** code from `supabase_edge_function_send_notification_v2.ts`
5. Paste into the editor
6. Click **"Deploy"**

#### Set Secrets:

1. Go to **Project Settings** → **Edge Functions** → **Secrets**
2. Add these 3 secrets:

```
FIREBASE_PROJECT_ID = (your project_id from JSON)
FIREBASE_PRIVATE_KEY = (your private_key from JSON - include the BEGIN/END lines)
FIREBASE_CLIENT_EMAIL = (your client_email from JSON)
```

**Example:**
```
FIREBASE_PROJECT_ID = pdstailor
FIREBASE_PRIVATE_KEY = -----BEGIN PRIVATE KEY-----
MIIEvQIBADANBgkqhkiG9w0BAQEFAASCBKcwggSjAgEAAoIBAQC...
(very long key)
...
-----END PRIVATE KEY-----
FIREBASE_CLIENT_EMAIL = firebase-adminsdk-abc123@pdstailor.iam.gserviceaccount.com
```

---

### Step 4: Add Route to App (1 min)

Open `lib/core/router.dart`:

**Add import at top:**
```dart
import 'package:tailor_assistant/features/admin/presentation/send_notification_screen.dart';
```

**Add route in routes list:**
```dart
GoRoute(
  path: '/admin/send-notification',
  builder: (context, state) => const SendNotificationScreen(),
),
```

---

### Step 5: Rebuild & Test (2 min)

```bash
flutter build apk --release
```

Install on your phone and test!

---

## 🎯 How to Use:

1. Open app → **Settings**
2. Tap **"Send Push Notification"**
3. Choose target (All Users / Tailors / Customers)
4. Enter title and message
5. Preview
6. Tap **"Send Notification"**

✅ Done! Users receive notification instantly!

---

## 🐛 Troubleshooting:

### "Firebase credentials not configured"
- Check all 3 secrets are set in Supabase
- Verify private key includes BEGIN/END lines
- Make sure no extra spaces in secrets

### "No tokens found"
- Users must open app at least once
- Check `fcm_tokens` table in Supabase
- Tokens are saved automatically when app opens

### "Permission denied"
- Make sure SQL script ran successfully
- Check RLS policies in Supabase

---

## ✅ Verification:

### Check if Edge Function is deployed:
1. Supabase Dashboard → Edge Functions
2. You should see `send-push-notification` listed
3. Status should be "Active"

### Check if secrets are set:
1. Project Settings → Edge Functions → Secrets
2. You should see 3 secrets listed

### Check if tokens are being saved:
1. Open app on your phone
2. Go to Supabase Dashboard → Table Editor
3. Open `fcm_tokens` table
4. You should see your token listed

---

## 🎉 Success!

Once set up, you can send notifications anytime from your app!

**No need to use Firebase Console anymore!** 🚀
