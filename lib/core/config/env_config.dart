import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hive_flutter/hive_flutter.dart';

class EnvConfig {
  static String? _supabaseUrl;
  static String? _supabaseAnonKey;

  /// Initialize environment configuration
  /// Priority: .env file > Settings page (Hive storage)
  static Future<void> initialize() async {
    try {
      // Try to load .env file
      await dotenv.load(fileName: '.env');

      // Get values from .env
      final envUrl = dotenv.env['SUPABASE_URL'];
      final envKey = dotenv.env['SUPABASE_ANON_KEY'];

      // Use .env values if they exist and are not empty
      if (envUrl != null &&
          envUrl.isNotEmpty &&
          envKey != null &&
          envKey.isNotEmpty) {
        _supabaseUrl = envUrl;
        _supabaseAnonKey = envKey;
        print('✅ Using Supabase credentials from .env file');
        return;
      }
    } catch (e) {
      print('⚠️ .env file not found or empty, falling back to Settings');
    }

    // Fallback to Settings page (Hive storage)
    try {
      final box = await Hive.openBox('settings');
      final settingsUrl = box.get('supabaseUrl', defaultValue: '');
      final settingsKey = box.get('supabaseAnonKey', defaultValue: '');

      if (settingsUrl.isNotEmpty && settingsKey.isNotEmpty) {
        _supabaseUrl = settingsUrl;
        _supabaseAnonKey = settingsKey;
        print('✅ Using Supabase credentials from Settings page');
      } else {
        print(
          '⚠️ No Supabase credentials found. Please configure in Settings.',
        );
      }
    } catch (e) {
      print('❌ Error loading settings: $e');
    }
  }

  /// Get Supabase URL (from .env or Settings)
  static String? get supabaseUrl => _supabaseUrl;

  /// Get Supabase Anon Key (from .env or Settings)
  static String? get supabaseAnonKey => _supabaseAnonKey;

  /// Check if credentials are configured
  static bool get hasCredentials =>
      _supabaseUrl != null &&
      _supabaseUrl!.isNotEmpty &&
      _supabaseAnonKey != null &&
      _supabaseAnonKey!.isNotEmpty;

  /// Refresh credentials (useful after updating Settings page)
  static Future<void> refresh() async {
    await initialize();
  }
}
