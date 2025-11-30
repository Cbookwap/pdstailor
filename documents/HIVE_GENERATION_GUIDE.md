# Hive Type Adapter Generation Guide

## Required Step Before Running the App

You need to generate Hive type adapters for all the new models. Run this command:

```bash
flutter packages pub run build_runner build --delete-conflicting-outputs
```

This will generate `.g.dart` files for:
- `order_model.dart`
- `appointment_model.dart`
- `payment_model.dart`
- `quote_model.dart`
- `notification_model.dart`
- `portfolio_item_model.dart`
- `user_profile_model.dart`

## If You Get Errors

If you see "part of" errors, make sure each model file has:

```dart
part 'model_name.g.dart';
```

at the top after imports.

## After Generation

The app will be able to:
- Store orders, appointments, payments offline
- Sync with Supabase when online
- Persist user profiles and notifications
- Cache portfolio items

Run the command now before testing the app!
