import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:tailor_assistant/core/theme/app_colors.dart';
import 'package:tailor_assistant/features/jobs/domain/entities/job.dart';
import 'package:tailor_assistant/features/jobs/presentation/providers/job_provider.dart';

class JobListScreen extends ConsumerWidget {
  const JobListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobsAsync = ref.watch(jobListProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Jobs'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Active'),
              Tab(text: 'Completed'),
            ],
          ),
        ),
        body: jobsAsync.when(
          data: (jobs) {
            final activeJobs = jobs.where((j) => j.status != JobStatus.completed && j.status != JobStatus.delivered).toList();
            final completedJobs = jobs.where((j) => j.status == JobStatus.completed || j.status == JobStatus.delivered).toList();

            return TabBarView(
              children: [
                _JobListView(jobs: activeJobs),
                _JobListView(jobs: completedJobs),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(child: Text('Error: $err')),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => context.push('/jobs/add'),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}

class _JobListView extends StatelessWidget {
  final List<Job> jobs;

  const _JobListView({required this.jobs});

  @override
  Widget build(BuildContext context) {
    if (jobs.isEmpty) {
      return const Center(child: Text('No jobs found.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: jobs.length,
      itemBuilder: (context, index) {
        final job = jobs[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            title: Text(job.description, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Due: ${DateFormat.yMMMd().format(job.deliveryDate)}'),
                Text('Balance: ₦${job.balance.toStringAsFixed(2)}', 
                  style: TextStyle(color: job.balance > 0 ? AppColors.error : AppColors.success)),
              ],
            ),
            trailing: Chip(
              label: Text(job.status.name.toUpperCase()),
              backgroundColor: AppColors.primaryLight.withOpacity(0.1),
            ),
            onTap: () {
              context.push('/jobs/${job.id}');
            },
          ),
        );
      },
    );
  }
}
