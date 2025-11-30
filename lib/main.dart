import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'core/theme/app_theme.dart';
import 'core/router.dart';
import 'core/services/storage_service.dart';
import 'core/config/env_config.dart';
import 'core/services/supabase_service.dart';
import 'core/services/firebase_service.dart';
import 'features/settings/presentation/appearance_settings.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  try {
    await Firebase.initializeApp();
    print('✅ Firebase initialized successfully');

    // Initialize Firebase Crashlytics
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;

    // Initialize Firebase Messaging
    await FirebaseService().initialize();
  } catch (e) {
    print('⚠️ Firebase initialization failed: $e');
    print('   Continue without Firebase features');
  }

  // Initialize storage
  await StorageService.init();

  // Initialize environment config (loads .env or Settings)
  await EnvConfig.initialize();

  // Initialize Supabase if credentials are available
  if (EnvConfig.hasCredentials) {
    try {
      await SupabaseService().initialize(
        url: EnvConfig.supabaseUrl!,
        anonKey: EnvConfig.supabaseAnonKey!,
      );
      print('✅ Supabase initialized successfully');
    } catch (e) {
      print('⚠️ Supabase initialization failed: $e');
    }
  } else {
    print(
      '⚠️ No Supabase credentials found. Configure in Settings → Database.',
    );
  }

  runApp(const ProviderScope(child: TailorApp()));
}

class TailorApp extends ConsumerWidget {
  const TailorApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'PDSTailor',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
