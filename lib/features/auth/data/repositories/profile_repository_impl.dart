import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tailor_assistant/core/services/supabase_service.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../models/user_profile_model.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final Box<UserProfileModel> _box;
  final SupabaseClient? _supabase;

  ProfileRepositoryImpl(this._box) : _supabase = SupabaseService().client;

  @override
  Future<UserProfile?> getCurrentProfile() async {
    if (_supabase == null) {
      // Return from local storage
      if (_box.isNotEmpty) {
        return _box.values.first.toEntity();
      }
      return null;
    }

    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return null;

      // Try to fetch from Supabase
      final response = await _supabase
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();

      if (response != null) {
        final model = UserProfileModel.fromJson(response);
        await _box.put(userId, model);
        return model.toEntity();
      }

      // Fallback to local
      final localModel = _box.get(userId);
      return localModel?.toEntity();
    } catch (e) {
      // Return from local storage on error
      if (_box.isNotEmpty) {
        return _box.values.first.toEntity();
      }
      return null;
    }
  }

  @override
  Future<void> saveProfile(UserProfile profile) async {
    final model = UserProfileModel.fromEntity(profile);
    await _box.put(profile.id, model);

    if (_supabase != null) {
      try {
        await _supabase.from('profiles').insert(model.toJson());
      } catch (e) {
        // Queue for sync
      }
    }
  }

  @override
  Future<void> updateProfile(UserProfile profile) async {
    final model = UserProfileModel.fromEntity(profile);
    await _box.put(profile.id, model);

    if (_supabase != null) {
      try {
        await _supabase
            .from('profiles')
            .update(model.toJson())
            .eq('id', profile.id);
      } catch (e) {
        // Queue for sync
      }
    }
  }

  @override
  Future<UserProfile?> getProfile(String userId) async {
    return getProfileById(userId);
  }

  @override
  Future<UserProfile?> getProfileById(String userId) async {
    // Try local first
    final localModel = _box.get(userId);
    if (localModel != null) {
      return localModel.toEntity();
    }

    // Try Supabase
    if (_supabase != null) {
      try {
        final response = await _supabase
            .from('profiles')
            .select()
            .eq('id', userId)
            .maybeSingle();

        if (response != null) {
          final model = UserProfileModel.fromJson(response);
          await _box.put(userId, model);
          return model.toEntity();
        }
      } catch (e) {
        // Silent fail
      }
    }

    return null;
  }
}
