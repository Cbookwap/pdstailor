import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:tailor_assistant/core/services/ai_fashion_service.dart';
import 'package:tailor_assistant/core/theme/app_colors.dart';

class AICopywriterScreen extends StatefulWidget {
  const AICopywriterScreen({super.key});

  @override
  State<AICopywriterScreen> createState() => _AICopywriterScreenState();
}

class _AICopywriterScreenState extends State<AICopywriterScreen> {
  final AIFashionService _aiService = AIFashionService();

  String? _todaysCopy;
  bool _isLoading = false;

  String _shopName = 'Your Tailor Shop';
  String? _address;
  String? _phoneNumber;

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _checkAndLoadCopy();
  }

  Future<void> _loadSettings() async {
    final box = await Hive.openBox('settings');
    setState(() {
      _shopName = box.get('shopName', defaultValue: 'Your Tailor Shop');
      _address = box.get('shopAddress');
      _phoneNumber = box.get('shopPhone');
    });
  }

  Future<void> _checkAndLoadCopy() async {
    final box = await Hive.openBox('ai_copy');
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final savedDate = box.get('lastGeneratedDate');
    final savedCopy = box.get('todaysCopy');

    if (savedDate == today && savedCopy != null) {
      // Already generated today
      setState(() {
        _todaysCopy = savedCopy;
      });
    } else {
      // Generate new copy for today
      await _generateCopy();
    }
  }

  Future<void> _generateCopy() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final copy = await _aiService.generateSocialMediaCopy(
        shopName: _shopName,
        address: _address,
        phoneNumber: _phoneNumber,
      );

      final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

      // Save to Hive
      final box = await Hive.openBox('ai_copy');
      await box.put('todaysCopy', copy);
      await box.put('lastGeneratedDate', today);

      setState(() {
        _todaysCopy = copy;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Fresh copy generated!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Failed to generate copy. Check your API key in settings.',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _copyToClipboard() {
    if (_todaysCopy != null) {
      Clipboard.setData(ClipboardData(text: _todaysCopy!));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Copied to clipboard! Ready to post 🚀'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _shareToSocial() {
    // In a real app, you'd integrate with share plugins
    _copyToClipboard();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Copy has been copied! Now paste it on your social media.',
        ),
        duration: Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final today = DateFormat('EEEE, MMMM d, yyyy').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Copywriter'),
        actions: [
          if (_todaysCopy != null)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _isLoading ? null : _generateCopy,
              tooltip: 'Generate new copy',
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Card
            Card(
              color: AppColors.primary,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.edit_note,
                          color: Colors.white,
                          size: 32,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Daily Social Media Copy',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                today,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Info Card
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
                          'Smart & Seasonal',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'AI generates unique, highly converting copy daily. It automatically adapts to seasons, holidays, and special occasions to attract more customers!',
                      style: TextStyle(fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Loading or Copy Display
            if (_isLoading)
              const Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('AI is crafting your perfect copy...'),
                  ],
                ),
              )
            else if (_todaysCopy != null) ...[
              // Copy Display Card
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Today\'s Copy',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green.shade100,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  size: 16,
                                  color: Colors.green.shade700,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Fresh',
                                  style: TextStyle(
                                    color: Colors.green.shade700,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      Text(
                        _todaysCopy!,
                        style: const TextStyle(fontSize: 16, height: 1.6),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _copyToClipboard,
                      icon: const Icon(Icons.copy),
                      label: const Text('Copy Text'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _shareToSocial,
                      icon: const Icon(Icons.share),
                      label: const Text('Share'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Tips Card
              Card(
                color: Colors.orange.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.lightbulb, color: Colors.orange.shade700),
                          const SizedBox(width: 8),
                          Text(
                            'Pro Tips',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.orange.shade700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildTip(
                        'Post during peak hours (7-9 AM, 12-2 PM, 7-9 PM)',
                      ),
                      _buildTip('Add relevant photos of your work'),
                      _buildTip('Engage with comments quickly'),
                      _buildTip(
                        'Use relevant hashtags (#fashion #tailoring #style)',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTip(String tip) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(fontSize: 16)),
          Expanded(child: Text(tip, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}
