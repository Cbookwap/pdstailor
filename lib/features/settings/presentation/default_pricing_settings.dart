import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../core/theme/app_colors.dart';

class DefaultPricingSettings extends StatefulWidget {
  const DefaultPricingSettings({super.key});

  @override
  State<DefaultPricingSettings> createState() => _DefaultPricingSettingsState();
}

class _DefaultPricingSettingsState extends State<DefaultPricingSettings> {
  late Box _settingsBox;
  final Map<String, double> _defaultPrices = {};
  final List<String> _categories = [
    'Ankara Dress',
    'Lace Dress',
    'Senator Wear',
    'Kaftan',
    'Gown',
    'Suit',
    'Asoebi',
    'Native Wear',
    'Trouser',
    'Shirt',
  ];

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    _settingsBox = await Hive.openBox('settings');
    setState(() {
      for (var category in _categories) {
        _defaultPrices[category] = _settingsBox.get(
          'price_$category',
          defaultValue: 0.0,
        );
      }
    });
  }

  Future<void> _savePrice(String category, double price) async {
    await _settingsBox.put('price_$category', price);
  }

  void _showEditDialog(String category) {
    final controller = TextEditingController(
      text: _defaultPrices[category]?.toString() ?? '0',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Set Price for $category'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Price (₦)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final price = double.tryParse(controller.text) ?? 0;
              setState(() => _defaultPrices[category] = price);
              _savePrice(category, price);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Default Pricing')),
      body: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Set default prices for common items. These will be pre-filled when creating quotes.',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ),
          ..._categories.map((category) {
            final price = _defaultPrices[category] ?? 0;
            return ListTile(
              title: Text(category),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '₦${price.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => _showEditDialog(category),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
