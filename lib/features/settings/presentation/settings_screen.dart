import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:tailor_assistant/core/theme/app_colors.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.go('/'),
        ),
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          _SettingsCategory(
            icon: Icons.store,
            title: 'Shop Branding',
            subtitle: 'Logo, name, address, social media, bank account',
            onTap: () => context.push('/settings/branding'),
          ),
          _SettingsCategory(
            icon: Icons.smart_toy,
            title: 'AI Configuration',
            subtitle: 'OpenRouter API key for prayers & business tips',
            onTap: () => context.push('/settings/ai'),
          ),
          const Divider(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'AI-Powered Features',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          _SettingsCategory(
            icon: Icons.palette,
            title: 'AI Fashion Advisor',
            subtitle: 'Color matching, palettes, style tips & solutions',
            onTap: () => context.push('/ai-fashion-advisor'),
          ),
          _SettingsCategory(
            icon: Icons.emoji_emotions,
            title: 'AI Funny Critique',
            subtitle: 'Get hilarious reviews of your completed work',
            onTap: () => context.push('/ai-funny-critique'),
          ),
          _SettingsCategory(
            icon: Icons.edit_note,
            title: 'AI Copywriter',
            subtitle: 'Daily social media copy that converts',
            onTap: () => context.push('/ai-copywriter'),
          ),
          const Divider(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'General Settings',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          _SettingsCategory(
            icon: Icons.api,
            title: 'Image API Keys',
            subtitle: 'Pixabay, Pexels, Unsplash, Google Custom Search',
            onTap: () => context.push('/settings/api-keys'),
          ),
          _SettingsCategory(
            icon: Icons.cloud,
            title: 'Cloud Database',
            subtitle: 'Connect to Supabase for data sync & backup',
            onTap: () => context.push('/settings/database'),
          ),
          _SettingsCategory(
            icon: Icons.palette,
            title: 'Appearance',
            subtitle: 'Theme, dark mode, colors',
            onTap: () => context.push('/settings/appearance'),
          ),
          _SettingsCategory(
            icon: Icons.notifications,
            title: 'Notifications',
            subtitle: 'Manage notification preferences',
            onTap: () => context.push('/settings/notifications'),
          ),
          _SettingsCategory(
            icon: Icons.access_time,
            title: 'Business Hours',
            subtitle: 'Set your shop opening hours',
            onTap: () => context.push('/settings/business-hours'),
          ),
          _SettingsCategory(
            icon: Icons.attach_money,
            title: 'Default Pricing',
            subtitle: 'Set default prices for common items',
            onTap: () => context.push('/settings/pricing'),
          ),
          _SettingsCategory(
            icon: Icons.send,
            title: 'Send Push Notification',
            subtitle: 'Send notifications to users (Admin)',
            onTap: () => context.push('/admin/send-notification'),
          ),
          _SettingsCategory(
            icon: Icons.notifications_active,
            title: 'FCM Token (Testing)',
            subtitle: 'View your Firebase Cloud Messaging token',
            onTap: () => context.push('/settings/fcm-token'),
          ),
          _SettingsCategory(
            icon: Icons.system_update,
            title: 'App Updates',
            subtitle: 'Check for updates and version info',
            onTap: () => context.push('/settings/updates'),
          ),
          _SettingsCategory(
            icon: Icons.info,
            title: 'About',
            subtitle: 'App version, credits, help',
            onTap: () async {
              final box = await Hive.openBox('settings');
              final shopName = box.get(
                'shopName',
                defaultValue: 'Peculiar Digitals',
              );
              final currentYear = DateTime.now().year;

              if (context.mounted) {
                showAboutDialog(
                  context: context,
                  applicationName: 'PDSTailor',
                  applicationVersion: '1.0.0',
                  applicationLegalese: '© $currentYear Peculiar Digitals',
                  children: [
                    const SizedBox(height: 16),
                    const Text('Developed by Peculiar Digitals'),
                    const SizedBox(height: 8),
                    const Text('Contact: +2349122533236'),
                  ],
                );
              }
            },
          ),
        ],
      ),
    );
  }
}

class _SettingsCategory extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingsCategory({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withOpacity(0.1),
          child: Icon(icon, color: AppColors.primary),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
