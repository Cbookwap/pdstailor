import '../entities/job.dart';

abstract class JobRepository {
  Future<List<Job>> getJobs();
  Future<Job?> getJob(String id);
  Future<void> saveJob(Job job);
  Future<void> deleteJob(String id);
  Future<List<Job>> getJobsByCustomer(String customerId);
  Future<List<Job>> getUpcomingJobs();
}
