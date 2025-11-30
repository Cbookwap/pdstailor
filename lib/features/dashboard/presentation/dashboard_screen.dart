import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tailor_assistant/core/theme/app_colors.dart';
import 'package:tailor_assistant/features/auth/presentation/providers/auth_provider.dart';
import 'package:tailor_assistant/features/notifications/presentation/providers/notification_provider.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  final Widget child;

  const DashboardScreen({super.key, required this.child});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  int _selectedIndex = 0;

  void _onItemTapped(int index, String route) {
    setState(() {
      _selectedIndex = index;
    });
    context.go(route);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isAdminOrGuest = authState.isAdmin || authState.isGuest;

    // Define menu items based on role
    final List<Map<String, dynamic>> menuItems = [
      {'icon': Icons.dashboard, 'label': 'Dashboard', 'route': '/'},
      if (isAdminOrGuest) ...{
        {'icon': Icons.people, 'label': 'Customers', 'route': '/customers'},
        {'icon': Icons.shopping_bag, 'label': 'Orders', 'route': '/orders'},
        {
          'icon': Icons.calendar_today,
          'label': 'Appointments',
          'route': '/appointments',
        },
        {'icon': Icons.description, 'label': 'Quotes', 'route': '/quotes'},
      },
      {
        'icon': Icons.photo_library,
        'label': 'Portfolio',
        'route': isAdminOrGuest ? '/portfolio' : '/gallery',
      },
      {
        'icon': Icons.lightbulb,
        'label': 'Inspiration',
        'route': '/inspiration',
      },
      if (isAdminOrGuest)
        {'icon': Icons.settings, 'label': 'Settings', 'route': '/settings'},
    ];

    return Scaffold(
      body: Row(
        children: [
          // DesktopTablet Navigation Rail (Hidden on Mobile)
          if (MediaQuery.of(context).size.width >= 640)
            NavigationRail(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (int index) {
                _onItemTapped(index, menuItems[index]['route']);
              },
              labelType: NavigationRailLabelType.all,
              destinations: menuItems.map((item) {
                return NavigationRailDestination(
                  icon: Icon(item['icon']),
                  label: Text(item['label']),
                );
              }).toList(),
            ),

          // Main Content
          Expanded(
            child: Scaffold(
              appBar: AppBar(
                backgroundColor: const Color(0xFFF5D769), // Light Gold
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(20),
                    bottomRight: Radius.circular(20),
                  ),
                ),
                title: const Text('PDSTailor Assistant'),
                actions: [
                  // Notifications icon with badge
                  Consumer(
                    builder: (context, ref, child) {
                      final unreadCountAsync = ref.watch(
                        unreadNotificationCountProvider,
                      );
                      return unreadCountAsync.when(
                        data: (count) => Stack(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.notifications),
                              onPressed: () => context.push('/notifications'),
                            ),
                            if (count > 0)
                              Positioned(
                                right: 8,
                                top: 8,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  constraints: const BoxConstraints(
                                    minWidth: 16,
                                    minHeight: 16,
                                  ),
                                  child: Text(
                                    count > 9 ? '9+' : count.toString(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        loading: () => IconButton(
                          icon: const Icon(Icons.notifications),
                          onPressed: () => context.push('/notifications'),
                        ),
                        error: (_, __) => IconButton(
                          icon: const Icon(Icons.notifications),
                          onPressed: () => context.push('/notifications'),
                        ),
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.logout),
                    onPressed: () {
                      ref.read(authProvider.notifier).signOut();
                      context.go('/login');
                    },
                  ),
                ],
              ),
              drawer: MediaQuery.of(context).size.width < 640
                  ? Drawer(
                      child: ListView(
                        padding: EdgeInsets.zero,
                        children: [
                          UserAccountsDrawerHeader(
                            accountName: Text(
                              authState.user?.userMetadata?['full_name'] ??
                                  'Guest',
                            ),
                            accountEmail: Text(
                              authState.user?.email ?? 'Dev Mode',
                            ),
                            currentAccountPicture: const CircleAvatar(
                              backgroundColor: Colors.white,
                              child: Icon(
                                Icons.person,
                                size: 40,
                                color: AppColors.primary,
                              ),
                            ),
                            decoration: const BoxDecoration(
                              color: Color(0xFFC4A339),
                            ),
                          ),
                          ...menuItems.asMap().entries.map((entry) {
                            final idx = entry.key;
                            final item = entry.value;
                            return ListTile(
                              leading: Icon(item['icon']),
                              title: Text(item['label']),
                              selected: _selectedIndex == idx,
                              onTap: () {
                                Navigator.pop(context); // Close drawer first
                                _onItemTapped(idx, item['route']);
                              },
                            );
                          }),
                        ],
                      ),
                    )
                  : null,
              body: widget.child,
            ),
          ),
        ],
      ),
      // Modern Bottom Navigation Bar with rounded container
      bottomNavigationBar: MediaQuery.of(context).size.width < 640
          ? Container(
              margin: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Container(
                  height: 60,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildNavItem(0, Icons.home_rounded, 'Home', '/'),
                      if (isAdminOrGuest)
                        _buildNavItem(1, Icons.work_rounded, 'Jobs', '/jobs'),
                      // Center action button
                      if (isAdminOrGuest) _buildCenterActionButton(),
                      if (isAdminOrGuest)
                        _buildNavItem(
                          2,
                          Icons.people_rounded,
                          'Customers',
                          '/customers',
                        ),
                      _buildNavItem(
                        isAdminOrGuest ? 3 : 1,
                        Icons.more_horiz_rounded,
                        'More',
                        '/settings',
                      ),
                    ],
                  ),
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label, String route) {
    final isSelected = _selectedIndex == index;

    return Expanded(
      child: InkWell(
        onTap: () => _onItemTapped(index, route),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary.withOpacity(0.15)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: isSelected ? AppColors.primary : Colors.grey.shade600,
                  size: 20,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                label,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? AppColors.primary : Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCenterActionButton() {
    return Transform.translate(
      offset: const Offset(0, -15), // Raise button slightly
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        child: Material(
          elevation: 6,
          borderRadius: BorderRadius.circular(14),
          shadowColor: AppColors.primary.withOpacity(0.4),
          child: InkWell(
            onTap: () {
              // Show action sheet with quick actions
              showModalBottomSheet(
                context: context,
                backgroundColor: Colors.transparent,
                builder: (context) => Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Quick Actions',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _quickActionButton(
                            icon: Icons.person_add_rounded,
                            label: 'Add Customer',
                            onTap: () {
                              Navigator.pop(context);
                              context.push('/add-customer');
                            },
                          ),
                          _quickActionButton(
                            icon: Icons.add_task_rounded,
                            label: 'New Job',
                            onTap: () {
                              Navigator.pop(context);
                              context.push('/jobs/add');
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              );
            },
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFF5D769), Color(0xFFF5D769)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.add_rounded,
                color: Color(0xFFC4A339),
                size: 24,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _quickActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 80,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.primary, size: 28),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
