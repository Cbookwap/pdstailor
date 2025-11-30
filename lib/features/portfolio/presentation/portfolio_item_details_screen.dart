import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../domain/entities/portfolio_item.dart';
import 'providers/portfolio_provider.dart';

class PortfolioItemDetailsScreen extends ConsumerWidget {
  final PortfolioItem item;

  const PortfolioItemDetailsScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Portfolio Item'),
        actions: [
          PopupMenuButton(
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'share', child: Text('Share')),
              const PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
            onSelected: (value) async {
              if (value == 'delete') {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Delete Item'),
                    content: const Text(
                      'Are you sure you want to delete this portfolio item?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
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
                  await ref
                      .read(portfolioListProvider.notifier)
                      .deleteItem(item.id);
                  if (context.mounted) {
                    Navigator.pop(context);
                  }
                }
              }
            },
          ),
        ],
      ),
      body: ListView(
        children: [
          // Image
          item.imageUrl.isNotEmpty
              ? Image.network(
                  item.imageUrl,
                  height: 300,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 300,
                    color: Colors.grey[300],
                    child: const Icon(Icons.image, size: 64),
                  ),
                )
              : Container(
                  height: 300,
                  color: Colors.grey[300],
                  child: const Icon(Icons.image, size: 64),
                ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                if (item.title?.isNotEmpty ?? false)
                  Text(
                    item.title!,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                const SizedBox(height: 8),

                // Category
                if (item.styleCategory?.isNotEmpty ?? false)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      item.styleCategory!,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                const SizedBox(height: 16),

                // Stats
                Row(
                  children: [
                    Icon(Icons.visibility, size: 20, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      '${item.viewsCount} views',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    const SizedBox(width: 24),
                    Icon(Icons.favorite, size: 20, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      '${item.likesCount} likes',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Description
                if (item.description?.isNotEmpty ?? false) ...[
                  const Text(
                    'Description',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(item.description!),
                  const SizedBox(height: 16),
                ],

                // Visibility
                Row(
                  children: [
                    Icon(
                      item.isPublic ? Icons.public : Icons.lock,
                      size: 20,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 8),
                    Text(
                      item.isPublic ? 'Public' : 'Private',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Date
                Text(
                  'Added ${DateFormat('MMM dd, yyyy').format(item.createdAt)}',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
