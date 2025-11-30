import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:tailor_assistant/core/services/ai_quote_service.dart';
import 'package:tailor_assistant/features/settings/presentation/providers/settings_provider.dart';

class AIConfigSettings extends ConsumerStatefulWidget {
  const AIConfigSettings({super.key});

  @override
  ConsumerState<AIConfigSettings> createState() => _AIConfigSettingsState();
}

class _AIConfigSettingsState extends ConsumerState<AIConfigSettings> {
  final _openRouterKeyController = TextEditingController();
  final AIQuoteService _aiService = AIQuoteService();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final box = await Hive.openBox('settings');
    setState(() {
      _openRouterKeyController.text = box.get('openRouterApiKey', defaultValue: '');
    });
  }

  bool _isTesting = false;
  bool? _connectionSuccess;
  String? _testMessage;

  Future<void> _testConnection() async {
    if (_openRouterKeyController.text.isEmpty) {
      setState(() {
        _connectionSuccess = false;
        _testMessage = 'Please enter an API Key';
      });
      return;
    }

    setState(() {
      _isTesting = true;
      _connectionSuccess = null;
      _testMessage = null;
    });

    try {
      _aiService.setApiKey(_openRouterKeyController.text);
      // Try to generate a short quote to test
      await _aiService.generateBusinessTip();
      
      setState(() {
        _connectionSuccess = true;
        _testMessage = 'Connection Successful! Key is valid.';
      });
    } catch (e) {
      setState(() {
        _connectionSuccess = false;
        _testMessage = 'Connection Failed. Check key.';
      });
    } finally {
      setState(() => _isTesting = false);
    }
  }

  Future<void> _saveSettings() async {
    final box = await Hive.openBox('settings');
    await box.put('openRouterApiKey', _openRouterKeyController.text);
    
    // Update AI service
    _aiService.setApiKey(_openRouterKeyController.text);
    
    // Refresh the provider
    ref.read(settingsProvider.notifier).refresh();
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('AI configuration saved!')),
      );
    }
  }

  @override
  void dispose() {
    _openRouterKeyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Configuration')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Colors.blue.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info, color: Colors.blue.shade700),
                      const SizedBox(width: 8),
                      Text(
                        'About OpenRouter',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'OpenRouter provides AI-powered daily prayers and business tips on your dashboard. '
                    'Get your free API key at openrouter.ai',
                    style: TextStyle(fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          const Text(
            'OpenRouter API Key',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _openRouterKeyController,
            decoration: const InputDecoration(
              labelText: 'API Key',
              prefixIcon: Icon(Icons.key),
              hintText: 'sk-or-v1-...',
              helperText: 'Leave empty to use fallback quotes',
            ),
            obscureText: true,
          ),

          const SizedBox(height: 32),

          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isTesting ? null : _testConnection,
                  icon: _isTesting 
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.wifi_tethering),
                  label: const Text('Test Key'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _saveSettings,
                  icon: const Icon(Icons.save),
                  label: const Text('Save Config'),
                ),
              ),
            ],
          ),
          
          if (_connectionSuccess != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _connectionSuccess! ? Colors.green.shade50 : Colors.red.shade50,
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
                        color: _connectionSuccess! ? Colors.green.shade900 : Colors.red.shade900,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 24),

          const Divider(),
          const SizedBox(height: 16),

          const Text(
            'Features Powered by AI',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          const ListTile(
            leading: Icon(Icons.volunteer_activism, color: Colors.purple),
            title: Text('Daily Prayer for Success'),
            subtitle: Text('Inspirational prayers generated daily'),
          ),
          const ListTile(
            leading: Icon(Icons.lightbulb, color: Colors.orange),
            title: Text('Business Tips'),
            subtitle: Text('Practical business advice updated daily'),
          ),
        ],
      ),
    );
  }
}
