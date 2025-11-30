import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:tailor_assistant/core/services/pdf_service.dart';
import 'package:tailor_assistant/features/jobs/domain/entities/job.dart';
import 'package:tailor_assistant/features/jobs/presentation/providers/job_provider.dart';

class JobDetailsScreen extends ConsumerWidget {
  final String jobId;

  const JobDetailsScreen({super.key, required this.jobId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobsAsync = ref.watch(jobListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Job Details')),
      body: jobsAsync.when(
        data: (jobs) {
          final job = jobs.firstWhere(
            (j) => j.id == jobId,
            orElse: () => throw Exception('Job not found'),
          );
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  job.description,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'Fabric: ${job.fabricType}',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                if (job.notes != null && job.notes!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'Notes:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Text(job.notes!),
                  ),
                ],
                const SizedBox(height: 16),
                _buildInfoCard(context, job),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final pdfService = ref.read(pdfServiceProvider);
                          await pdfService.generateReceipt(job);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Receipt generated successfully'),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.receipt),
                        label: const Text('Generate Receipt'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    if (job.status != JobStatus.completed &&
                        job.status != JobStatus.delivered)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            // Update job status logic here (need to add update method to controller)
                            // ref.read(jobListProvider.notifier).updateJobStatus(job.id, JobStatus.completed);
                          },
                          child: const Text('Mark as Completed'),
                        ),
                      ),
                    if (job.status != JobStatus.completed &&
                        job.status != JobStatus.delivered)
                      const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Delete Job'),
                              content: const Text(
                                'Are you sure you want to delete this job? This action cannot be undone.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text(
                                    'Delete',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                              ],
                            ),
                          );

                          if (confirm == true) {
                            ref
                                .read(jobListProvider.notifier)
                                .deleteJob(job.id);
                            if (context.mounted) {
                              context.pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Job deleted successfully'),
                                ),
                              );
                            }
                          }
                        },
                        icon: const Icon(Icons.delete, color: Colors.red),
                        label: const Text(
                          'Delete',
                          style: TextStyle(color: Colors.red),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.red),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, Job job) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildRow('Price', '₦${job.price.toStringAsFixed(2)}'),
            const Divider(),
            _buildRow('Deposit', '₦${job.deposit.toStringAsFixed(2)}'),
            const Divider(),
            _buildRow(
              'Balance',
              '₦${job.balance.toStringAsFixed(2)}',
              isBold: true,
            ),
            const Divider(),
            _buildRow('Due Date', DateFormat.yMMMd().format(job.deliveryDate)),
            const Divider(),
            _buildRow('Status', job.status.name.toUpperCase()),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: isBold ? 16 : 14,
            ),
          ),
        ],
      ),
    );
  }
}
