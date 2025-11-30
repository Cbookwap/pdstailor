import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';


class APIKeysSettings extends StatefulWidget {
  const APIKeysSettings({super.key});

  @override
  State<APIKeysSettings> createState() => _APIKeysSettingsState();
}

class _APIKeysSettingsState extends State<APIKeysSettings> {
  final _pixabayKeyController = TextEditingController();
  final _pexelsKeyController = TextEditingController();
  final _unsplashKeyController = TextEditingController();
  final _googleKeyController = TextEditingController();
  final _googleCxController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final box = await Hive.openBox('settings');
    setState(() {
      _pixabayKeyController.text = box.get('pixabayApiKey', defaultValue: '');
      _pexelsKeyController.text = box.get('pexelsApiKey', defaultValue: '');
      _unsplashKeyController.text = box.get('unsplashApiKey', defaultValue: '');
      _googleKeyController.text = box.get('googleApiKey', defaultValue: '');
      _googleCxController.text = box.get('googleCx', defaultValue: '');
    });
  }

  Future<void> _saveSettings() async {
    final box = await Hive.openBox('settings');
    await box.put('pixabayApiKey', _pixabayKeyController.text);
    await box.put('pexelsApiKey', _pexelsKeyController.text);
    await box.put('unsplashApiKey', _unsplashKeyController.text);
    await box.put('googleApiKey', _googleKeyController.text);
    await box.put('googleCx', _googleCxController.text);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('API keys saved!')));
    }
  }

  @override
  void dispose() {
    _pixabayKeyController.dispose();
    _pexelsKeyController.dispose();
    _unsplashKeyController.dispose();
    _googleKeyController.dispose();
    _googleCxController.dispose();
    super.dispose();
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Image API Keys')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Colors.blue.shade50,
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info, color: Colors.blue),
                      SizedBox(width: 8),
                      Text('About Image APIs', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text('These APIs power the Ideas page with latest Nigerian fashion trends. The app will automatically fallback between providers if one fails or hits rate limit.', style: TextStyle(fontSize: 13)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Pixabay
          const Text('Pixabay', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('200 requests/hour • pixabay.com/api/docs', style: TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 12),
          TextField(
            controller: _pixabayKeyController,
            decoration: const InputDecoration(labelText: 'Pixabay API Key', prefixIcon: Icon(Icons.image), hintText: 'Your Pixabay key'),
          ),
          const SizedBox(height: 24),
          // Pexels
          const Text('Pexels', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('200 requests/hour • pexels.com/api', style: TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 12),
          TextField(
            controller: _pexelsKeyController,
            decoration: const InputDecoration(labelText: 'Pexels API Key', prefixIcon: Icon(Icons.photo_library), hintText: 'Your Pexels key'),
          ),
          const SizedBox(height: 24),
          // Unsplash
          const Text('Unsplash', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('50 requests/hour • unsplash.com/developers', style: TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 12),
          TextField(
            controller: _unsplashKeyController,
            decoration: const InputDecoration(labelText: 'Unsplash Access Key', prefixIcon: Icon(Icons.photo_camera), hintText: 'Your Unsplash key'),
          ),
          const SizedBox(height: 24),
          // Google Custom Search
          const Text('Google Custom Search', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('100 requests/day (free) • developers.google.com/custom-search', style: TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 12),
          TextField(
            controller: _googleKeyController,
            decoration: const InputDecoration(labelText: 'Google API Key', prefixIcon: Icon(Icons.search), hintText: 'Your Google key'),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _googleCxController,
            decoration: const InputDecoration(labelText: 'Custom Search Engine ID (CX)', prefixIcon: Icon(Icons.settings), hintText: 'Your Search Engine ID'),
          ),
          const SizedBox(height: 32),
          // Save Button
          ElevatedButton.icon(
            onPressed: _saveSettings,
            icon: const Icon(Icons.save),
            label: const Text('Save API Keys'),
            style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
          ),
        ],
      ),
    );
  }
}
