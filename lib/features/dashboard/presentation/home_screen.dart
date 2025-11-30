import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:tailor_assistant/core/theme/app_colors.dart';
import 'package:tailor_assistant/features/auth/presentation/providers/auth_provider.dart';
import 'package:tailor_assistant/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:tailor_assistant/features/orders/presentation/providers/order_provider.dart';
import 'package:tailor_assistant/shared/widgets/animations.dart';
import 'widgets/quotes_carousel.dart';
import 'widgets/stats_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final isCustomer = !authState.isAdmin && !authState.isGuest;

    if (isCustomer) {
      return _CustomerHome(user: authState.user);
    }

    return _AdminHome();
  }
}

class _CustomerHome extends ConsumerWidget {
  final dynamic user; // Supabase User
  const _CustomerHome({required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // TODO: Filter jobs by current user's customer ID (need to link Auth User to Customer Entity)
    // For now, showing a welcome message and inspiration

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              color: AppColors.secondary,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hello, ${user?.userMetadata?['full_name'] ?? 'Fashionista'}!',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Ready to design your next outfit?',
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'Explore',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _ActionCard(
                    icon: Icons.lightbulb,
                    label: 'Inspiration',
                    onTap: () => context.go('/inspiration'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _ActionCard(
                    icon: Icons.photo_library,
                    label: 'Gallery',
                    onTap: () => context.go('/gallery'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),
            Center(
              child: Column(
                children: [
                  Icon(
                    Icons.construction,
                    size: 48,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Order Tracking Coming Soon',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminHome extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(dashboardStatsProvider);
    final ordersAsync = ref.watch(orderListProvider);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(dashboardStatsProvider);
          ref.invalidate(orderListProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Welcome Section
            Card(
              color: AppColors.primary,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Welcome Back!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      DateFormat.yMMMMd().format(DateTime.now()),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Motivational Quotes Carousel
            FadeInAnimation(
              duration: const Duration(milliseconds: 500),
              child: const QuotesCarousel(),
            ),
            const SizedBox(height: 24),

            // Quick Stats
            statsAsync.when(
              data: (stats) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Quick Overview',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: StatsCard(
                          icon: Icons.shopping_bag,
                          title: 'Active Orders',
                          value: stats.activeOrders.toString(),
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatsCard(
                          icon: Icons.people,
                          title: 'Customers',
                          value: stats.totalCustomers.toString(),
                          color: AppColors.secondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: StatsCard(
                          icon: Icons.check_circle,
                          title: 'Done Today',
                          value: stats.completedToday.toString(),
                          color: AppColors.success,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatsCard(
                          icon: Icons.account_balance,
                          title: 'Revenue',
                          value: '₦${stats.totalRevenue.toStringAsFixed(0)}',
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: StatsCard(
                          icon: Icons.payment,
                          title: 'Pending',
                          value: '₦${stats.pendingPayments.toStringAsFixed(0)}',
                          color: Colors.orange,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatsCard(
                          icon: Icons.calendar_today,
                          title: 'Appointments',
                          value: stats.upcomingAppointments.toString(),
                          color: Colors.purple,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => const Text('Error loading stats'),
            ),

            const SizedBox(height: 24),

            // Quick Actions
            const Text(
              'Quick Actions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _ActionCard(
                    icon: Icons.person_add,
                    label: 'Add Customer',
                    onTap: () => context.push('/add-customer'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ActionCard(
                    icon: Icons.add_task,
                    label: 'New Job',
                    onTap: () => context.push('/jobs/add'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // AI Features Section
            const Text(
              'AI-Powered Tools',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _ActionCard(
                    icon: Icons.palette,
                    label: 'Fashion Advisor',
                    onTap: () => context.push('/ai-fashion-advisor'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ActionCard(
                    icon: Icons.emoji_emotions,
                    label: 'Funny Critique',
                    onTap: () => context.push('/ai-funny-critique'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ActionCard(
                    icon: Icons.edit_note,
                    label: 'Copywriter',
                    onTap: () => context.push('/ai-copywriter'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Upcoming Deliveries
            ordersAsync.when(
              data: (orders) {
                final upcoming =
                    orders
                        .where(
                          (o) =>
                              o.status != 'completed' &&
                              o.status != 'delivered' &&
                              o.status != 'cancelled',
                        )
                        .where(
                          (o) =>
                              o.expectedCompletionDate != null &&
                              o.expectedCompletionDate!.isAfter(DateTime.now()),
                        )
                        .toList()
                      ..sort(
                        (a, b) => a.expectedCompletionDate!.compareTo(
                          b.expectedCompletionDate!,
                        ),
                      );

                if (upcoming.isEmpty) {
                  return const SizedBox.shrink();
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Upcoming Deliveries',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...upcoming
                        .take(3)
                        .map(
                          (order) => Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: AppColors.primary.withValues(
                                  alpha: 0.2,
                                ),
                                child: const Icon(
                                  Icons.event,
                                  color: AppColors.primary,
                                ),
                              ),
                              title: Text(order.description),
                              subtitle: Text(
                                'Due: ${DateFormat.MMMd().format(order.expectedCompletionDate!)}',
                              ),
                              trailing: Text(
                                '₦${order.balance.toStringAsFixed(0)}',
                                style: TextStyle(
                                  color: order.balance > 0
                                      ? Colors.red
                                      : Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              onTap: () => context.push('/order/${order.id}'),
                            ),
                          ),
                        ),
                  ],
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.surfaceVariant,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Icon(icon, size: 32, color: AppColors.primary),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
