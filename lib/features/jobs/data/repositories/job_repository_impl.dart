import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tailor_assistant/core/services/supabase_service.dart';
import '../../domain/entities/job.dart';
import '../../domain/repositories/job_repository.dart';
import '../models/job_model.dart';

class JobRepositoryImpl implements JobRepository {
  final Box<JobModel> _box;
  final SupabaseClient? _supabase;

  JobRepositoryImpl(this._box) : _supabase = SupabaseService().client;

  @override
  Future<List<Job>> getJobs() async {
    // 1. Return local data first
    final localData = _box.values.map((e) => e.toEntity()).toList();

    // 2. Sync in background
    _syncFromSupabase();

    return localData;
  }

  Future<void> _syncFromSupabase() async {
    if (_supabase == null) return;

    try {
      final response = await _supabase.from('jobs').select();
      final List<dynamic> data = response as List<dynamic>;

      for (var item in data) {
        final model = JobModel.fromJson(item);
        await _box.put(model.id, model);
      }
    } catch (e) {
      print('Job Sync error: $e');
    }
  }

  @override
  Future<Job?> getJob(String id) async {
    final model = _box.values.firstWhere(
      (e) => e.id == id,
      orElse: () => throw Exception('Job not found'),
    );
    return model.toEntity();
  }

  @override
  Future<void> saveJob(Job job) async {
    final model = JobModel.fromEntity(job);

    // 1. Save locally
    await _box.put(job.id, model);

    // 2. Sync to cloud
    if (_supabase != null) {
      try {
        await _supabase.from('jobs').upsert(model.toJson());
      } catch (e) {
        print('Job Save sync error: $e');
      }
    }
  }

  @override
  Future<void> deleteJob(String id) async {
    // 1. Delete locally
    await _box.delete(id);

    // 2. Sync to cloud
    if (_supabase != null) {
      try {
        await _supabase.from('jobs').delete().eq('id', id);
      } catch (e) {
        print('Job Delete sync error: $e');
      }
    }
  }

  @override
  Future<List<Job>> getJobsByCustomer(String customerId) async {
    return _box.values
        .where((e) => e.customerId == customerId)
        .map((e) => e.toEntity())
        .toList();
  }

  @override
  Future<List<Job>> getUpcomingJobs() async {
    final now = DateTime.now();
    return _box.values
        .where(
          (e) =>
              e.deliveryDate.isAfter(now) &&
              e.status != 'delivered' &&
              e.status != 'completed',
        )
        .map((e) => e.toEntity())
        .toList();
  }
}
