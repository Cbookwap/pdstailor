# ⚡ Quick Start: Admin Notifications (5 Steps)

## 🎯 Goal:
Send push notifications from your app instead of Firebase Console

---

## ✅ Step 1: Run SQL Script (2 min)

1. Open Supabase Dashboard
2. Go to **SQL Editor**
3. Copy all code from `supabase_fcm_tokens_table.sql`
4. Paste and click **"Run"**

---

## ✅ Step 2: Get Firebase Server Key (2 min)

1. Firebase Console → Your Project
2. Settings → Project Settings
3. Cloud Messaging tab
4. Copy **Server key** (starts with `AAAA...`)

---

## ✅ Step 3: Deploy Edge Function (5 min)

### Quick Method (Dashboard):

1. Supabase Dashboard → **Edge Functions**
2. Click **"Create function"**
3. Name: `send-push-notification`
4. Copy code from `supabase_edge_function_send_notification.ts`
5. Paste and **Deploy**
6. Go to **Settings** → **Secrets**
7. Add: `FIREBASE_SERVER_KEY` = (your key from step 2)

---

## ✅ Step 4: Add Route (1 min)

Open `lib/core/router.dart`, add at the top:

```dart
import 'package:tailor_assistant/features/admin/presentation/send_notification_screen.dart';
```

Then add this route in the routes list:

```dart
GoRoute(
  path: '/admin/send-notification',
  builder: (context, state) => const SendNotificationScreen(),
),
```

---

## ✅ Step 5: Rebuild & Test (2 min)

```bash
flutter build apk --release
```

Install on your phone and test!

---

## 🎉 Done!

**Now you can:**
1. Open app → Settings
2. Tap "Send Push Notification"
3. Write message
4. Send to all users or specific groups
5. Done! 🚀

---

## 📱 First Test:

1. Open the app
2. Go to Settings → "Send Push Notification"
3. Title: "Test"
4. Message: "It works!"
5. Target: "All Users"
6. Send!

You should receive the notification immediately! ✅

---

**Total Time: ~12 minutes**
**Difficulty: Easy**
**Cost: FREE**
