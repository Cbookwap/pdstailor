# 🔔 Admin Push Notification Setup Guide

## ✅ What's Been Created:

1. **Database Tables** - Store FCM tokens and notification history
2. **Firebase Service Update** - Auto-save tokens to Supabase
3. **Admin Screen** - Send notifications from your app
4. **Edge Function** - Backend to send notifications via Firebase

---

## 📋 Setup Steps (15 minutes)

### Step 1: Create Database Tables (2 minutes)

1. Go to your Supabase Dashboard
2. Click **SQL Editor**
3. Click **"New query"**
4. Copy and paste the contents of `supabase_fcm_tokens_table.sql`
5. Click **"Run"**

✅ This creates:
- `fcm_tokens` table (stores user device tokens)
- `notification_history` table (logs sent notifications)

---

### Step 2: Get Firebase Server Key (3 minutes)

1. Go to Firebase Console: https://console.firebase.google.com
2. Select your project (PDSTailor)
3. Click **Settings** (gear icon) → **Project settings**
4. Go to **Cloud Messaging** tab
5. Scroll down to **"Cloud Messaging API (Legacy)"**
6. Copy the **Server key** (starts with `AAAA...`)

**Important**: If you don't see the Server key:
- You may need to enable "Cloud Messaging API (Legacy)"
- Or use Firebase Admin SDK (more complex)

---

### Step 3: Deploy Supabase Edge Function (5 minutes)

#### Option A: Using Supabase CLI (Recommended)

```bash
# Install Supabase CLI (if not installed)
npm install -g supabase

# Login to Supabase
supabase login

# Link to your project
supabase link --project-ref YOUR_PROJECT_REF

# Create function directory
mkdir -p supabase/functions/send-push-notification

# Copy the edge function code
# Copy contents of supabase_edge_function_send_notification.ts
# to supabase/functions/send-push-notification/index.ts

# Set Firebase Server Key as secret
supabase secrets set FIREBASE_SERVER_KEY=YOUR_FIREBASE_SERVER_KEY

# Deploy function
supabase functions deploy send-push-notification
```

#### Option B: Using Supabase Dashboard

1. Go to Supabase Dashboard → **Edge Functions**
2. Click **"Create a new function"**
3. Name: `send-push-notification`
4. Copy code from `supabase_edge_function_send_notification.ts`
5. Paste into the editor
6. Click **"Deploy"**
7. Go to **Settings** → **Secrets**
8. Add secret: `FIREBASE_SERVER_KEY` = Your Firebase Server Key

---

### Step 4: Add Route to Your App (2 minutes)

Open `lib/core/router.dart` and add this route:

```dart
GoRoute(
  path: '/admin/send-notification',
  builder: (context, state) => const SendNotificationScreen(),
),
```

Add import at the top:
```dart
import 'package:tailor_assistant/features/admin/presentation/send_notification_screen.dart';
```

---

### Step 5: Rebuild and Test (3 minutes)

```bash
# Rebuild APK
flutter build apk --release

# Or run on device
flutter run
```

---

## 🎯 How to Use:

### Send Notification:

1. Open your app
2. Go to **Settings**
3. Tap **"Send Push Notification"**
4. Choose target:
   - **All Users** - Everyone
   - **Tailors** - Only tailors
   - **Customers** - Only customers
5. Enter title and message
6. Preview the notification
7. Tap **"Send Notification"**

✅ Done! All targeted users will receive the notification!

---

## 📱 Testing:

### Test 1: Send to Yourself
1. Make sure you're logged in
2. Send notification to "All Users"
3. You should receive it immediately

### Test 2: Send to Specific Group
1. Create a test customer account
2. Send to "Customers" only
3. Only customer accounts receive it

### Test 3: Check History
- Notifications are logged in `notification_history` table
- View in Supabase Dashboard → Table Editor

---

## 🔧 Troubleshooting:

### "Edge Function not found"
- Make sure you deployed the function
- Check function name is exactly: `send-push-notification`
- Verify in Supabase Dashboard → Edge Functions

### "Firebase Server Key invalid"
- Double-check the key from Firebase Console
- Make sure it's the **Server key**, not **Sender ID**
- Verify it's set as a secret in Supabase

### "No tokens found"
- Users must open the app at least once
- Tokens are saved automatically when app opens
- Check `fcm_tokens` table in Supabase

### "Permission denied"
- Make sure RLS policies are set up correctly
- Run the SQL script again if needed

---

## 💡 Advanced Features (Optional):

### Schedule Notifications:
Add a `scheduled_at` field and use Supabase cron jobs

### Rich Notifications:
Add images, actions, and custom data to notifications

### Notification Templates:
Create predefined templates for common notifications

### Analytics:
Track open rates and user engagement

---

## 🎉 You're Done!

You can now send push notifications directly from your app without going to Firebase Console!

**Use Cases:**
- ✅ Order ready notifications
- ✅ Payment reminders
- ✅ Appointment reminders
- ✅ Promotional messages
- ✅ App updates
- ✅ Special offers

---

## 📊 What Happens Behind the Scenes:

```
Your App (Admin Screen)
    ↓
Supabase Edge Function
    ↓
Firebase Cloud Messaging
    ↓
User's Phone (Notification)
```

**All automatic and instant!** 🚀
