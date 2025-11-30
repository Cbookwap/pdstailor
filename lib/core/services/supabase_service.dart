import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  bool _isInitialized = false;

  Future<void> initialize({required String url, required String anonKey}) async {
    if (_isInitialized) return;
    
    try {
      await Supabase.initialize(
        url: url,
        anonKey: anonKey,
      );
      _isInitialized = true;
    } catch (e) {
      // Handle initialization error or re-initialization attempt
      print('Supabase initialization error: $e');
      rethrow;
    }
  }

  Future<bool> testConnection(String url, String key) async {
    try {
      // Create a temporary client to test connection without initializing the global singleton if not needed
      final client = SupabaseClient(url, key);
      
      // Try a simple query. Assuming 'app_settings' table exists or just check health if possible.
      // Since we can't easily check health without a table, we'll try to fetch from a non-existent table 
      // and check if we get a specific error (like 404 or permission denied) vs a connection error.
      // OR better, just try to sign in anonymously or check a public table.
      // For now, let's assume if we can create the client and make a request, it's "connected".
      // A better test is to try to select from a table we expect to exist, e.g., app_settings.
      
      await client.from('app_settings').select().limit(1).maybeSingle();
      
      return true;
    } catch (e) {
      print('Connection test error: $e');
      // If the error is "relation does not exist", it means we connected but the table is missing.
      // This is still a "successful" connection to Supabase, just missing schema.
      if (e.toString().contains('relation "public.app_settings" does not exist')) {
        return true;
      }
      return false;
    }
  }
  
  SupabaseClient? get client {
    if (!_isInitialized) return null;
    return Supabase.instance.client;
  }
}
