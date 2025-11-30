import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tailor_assistant/core/services/storage_service.dart';
import 'package:tailor_assistant/features/jobs/data/repositories/job_repository_impl.dart';
import 'package:tailor_assistant/features/jobs/domain/entities/job.dart';
import 'package:tailor_assistant/features/jobs/domain/repositories/job_repository.dart';

final jobRepositoryProvider = Provider<JobRepository>((ref) {
  final box = ref.watch(jobBoxProvider);
  return JobRepositoryImpl(box);
});

final jobListProvider = StateNotifierProvider<JobListController, AsyncValue<List<Job>>>((ref) {
  final repository = ref.watch(jobRepositoryProvider);
  return JobListController(repository);
});

class JobListController extends StateNotifier<AsyncValue<List<Job>>> {
  final JobRepository _repository;

  JobListController(this._repository) : super(const AsyncValue.loading()) {
    loadJobs();
  }

  Future<void> loadJobs() async {
    try {
      final jobs = await _repository.getJobs();
      state = AsyncValue.data(jobs);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addJob(Job job) async {
    try {
      await _repository.saveJob(job);
      await loadJobs();
    } catch (e) {
      // Handle error
    }
  }

  Future<void> deleteJob(String id) async {
    try {
      await _repository.deleteJob(id);
      await loadJobs();
    } catch (e) {
      // Handle error
    }
  }
}
