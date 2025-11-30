import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:tailor_assistant/core/services/supabase_service.dart';
import 'package:tailor_assistant/features/settings/presentation/providers/settings_provider.dart';

class DatabaseSettings extends ConsumerStatefulWidget {
  const DatabaseSettings({super.key});

  @override
  ConsumerState<DatabaseSettings> createState() => _DatabaseSettingsState();
}

class _DatabaseSettingsState extends ConsumerState<DatabaseSettings> {
  final _urlController = TextEditingController();
  final _keyController = TextEditingController();
  bool _isTesting = false;
  bool? _connectionSuccess;
  String? _testMessage;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final box = await Hive.openBox('settings');
    setState(() {
      _urlController.text = box.get('supabaseUrl', defaultValue: '');
      _keyController.text = box.get('supabaseAnonKey', defaultValue: '');
    });
  }

  Future<void> _saveSettings() async {
    final box = await Hive.openBox('settings');
    await box.put('supabaseUrl', _urlController.text);
    await box.put('supabaseAnonKey', _keyController.text);

    // Refresh provider
    ref.read(settingsProvider.notifier).refresh();

    // Initialize Supabase if valid
    if (_urlController.text.isNotEmpty && _keyController.text.isNotEmpty) {
      try {
        await SupabaseService().initialize(
          url: _urlController.text,
          anonKey: _keyController.text,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Database settings saved and connected!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('⚠️ Settings saved but connection failed: $e'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Database settings saved!')),
        );
      }
    }
  }

  Future<void> _testConnection() async {
    if (_urlController.text.isEmpty || _keyController.text.isEmpty) {
      setState(() {
        _connectionSuccess = false;
        _testMessage = 'Please enter both URL and Key';
      });
      return;
    }

    setState(() {
      _isTesting = true;
      _connectionSuccess = null;
      _testMessage = null;
    });

    try {
      final success = await SupabaseService().testConnection(
        _urlController.text,
        _keyController.text,
      );

      setState(() {
        _connectionSuccess = success;
        _testMessage = success
            ? 'Connection Successful!'
            : 'Connection Failed. Check credentials.';
      });
    } catch (e) {
      setState(() {
        _connectionSuccess = false;
        _testMessage = 'Error: $e';
      });
    } finally {
      setState(() => _isTesting = false);
    }
  }

  @override
  void dispose() {
    _urlController.dispose();
    _keyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cloud Database')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Connect to Supabase',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Sync your data to the cloud to prevent data loss. You need to create a free project at supabase.com',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _urlController,
              decoration: const InputDecoration(
                labelText: 'Project URL',
                hintText: 'https://xyz.supabase.co',
                prefixIcon: Icon(Icons.link),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _keyController,
              decoration: const InputDecoration(
                labelText: 'Anon Key',
                hintText: 'eyJ...',
                prefixIcon: Icon(Icons.vpn_key),
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isTesting ? null : _testConnection,
                    icon: _isTesting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.wifi_tethering),
                    label: const Text('Test Connection'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _saveSettings,
                    icon: const Icon(Icons.save),
                    label: const Text('Save Settings'),
                  ),
                ),
              ],
            ),
            if (_connectionSuccess != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _connectionSuccess!
                      ? Colors.green.shade50
                      : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _connectionSuccess! ? Colors.green : Colors.red,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _connectionSuccess! ? Icons.check_circle : Icons.error,
                      color: _connectionSuccess! ? Colors.green : Colors.red,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _testMessage ?? '',
                        style: TextStyle(
                          color: _connectionSuccess!
                              ? Colors.green.shade900
                              : Colors.red.shade900,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 32),
            Card(
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue.shade700),
                        const SizedBox(width: 8),
                        Text(
                          'Database Setup',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade900,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'After connecting, the app will automatically sync your customers, jobs, and gallery items to Supabase. Your data is stored locally first, then synced to the cloud when available.',
                      style: TextStyle(
                        color: Colors.blue.shade900,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
