import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:tailor_assistant/features/settings/presentation/providers/settings_provider.dart';

class ShopBrandingSettings extends ConsumerStatefulWidget {
  const ShopBrandingSettings({super.key});

  @override
  ConsumerState<ShopBrandingSettings> createState() => _ShopBrandingSettingsState();
}

class _ShopBrandingSettingsState extends ConsumerState<ShopBrandingSettings> {
  final _shopNameController = TextEditingController();
  final _taglineController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _instagramController = TextEditingController();
  final _facebookController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _accountNameController = TextEditingController();
  
  String? _logoPath;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final box = await Hive.openBox('settings');
    setState(() {
      _shopNameController.text = box.get('shopName', defaultValue: 'Peculiar Couture');
      _taglineController.text = box.get('shopTagline', defaultValue: 'Your Tailor Assistant');
      _addressController.text = box.get('shopAddress', defaultValue: '');
      _phoneController.text = box.get('phoneContact', defaultValue: '');
      _instagramController.text = box.get('instagram', defaultValue: '');
      _facebookController.text = box.get('facebook', defaultValue: '');
      _whatsappController.text = box.get('whatsappBusiness', defaultValue: '');
      _bankNameController.text = box.get('bankName', defaultValue: '');
      _accountNumberController.text = box.get('accountNumber', defaultValue: '');
      _accountNameController.text = box.get('accountName', defaultValue: '');
      _logoPath = box.get('shopLogo');
    });
  }

  Future<void> _pickLogo() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
      );
      
      if (image != null) {
        setState(() {
          _logoPath = image.path;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking logo: $e')),
        );
      }
    }
  }

  Future<void> _saveSettings() async {
    final box = await Hive.openBox('settings');
    await box.put('shopName', _shopNameController.text);
    await box.put('shopTagline', _taglineController.text);
    await box.put('shopAddress', _addressController.text);
    await box.put('phoneContact', _phoneController.text);
    await box.put('instagram', _instagramController.text);
    await box.put('facebook', _facebookController.text);
    await box.put('whatsappBusiness', _whatsappController.text);
    await box.put('bankName', _bankNameController.text);
    await box.put('accountNumber', _accountNumberController.text);
    await box.put('accountName', _accountNameController.text);
    if (_logoPath != null) {
      await box.put('shopLogo', _logoPath);
    }
    
    // Refresh the provider
    ref.read(settingsProvider.notifier).refresh();
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Shop branding saved!')),
      );
    }
  }

  @override
  void dispose() {
    _shopNameController.dispose();
    _taglineController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _instagramController.dispose();
    _facebookController.dispose();
    _whatsappController.dispose();
    _bankNameController.dispose();
    _accountNumberController.dispose();
    _accountNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shop Branding')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Logo Upload
          Center(
            child: Column(
              children: [
                GestureDetector(
                  onTap: _pickLogo,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade400, width: 2),
                      image: _logoPath != null
                          ? DecorationImage(
                              image: FileImage(File(_logoPath!)),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: _logoPath == null
                        ? const Icon(Icons.add_photo_alternate, size: 48, color: Colors.grey)
                        : null,
                  ),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: _pickLogo,
                  icon: const Icon(Icons.upload),
                  label: Text(_logoPath == null ? 'Upload Logo' : 'Change Logo'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Shop Information
          const Text('Shop Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          TextField(
            controller: _shopNameController,
            decoration: const InputDecoration(
              labelText: 'Shop Name',
              prefixIcon: Icon(Icons.store),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _taglineController,
            decoration: const InputDecoration(
              labelText: 'Shop Tagline',
              prefixIcon: Icon(Icons.short_text),
              hintText: 'e.g. Your Tailor Assistant',
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _addressController,
            decoration: const InputDecoration(
              labelText: 'Address',
              prefixIcon: Icon(Icons.location_on),
            ),
            maxLines: 2,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _phoneController,
            decoration: const InputDecoration(
              labelText: 'Contact Phone',
              prefixIcon: Icon(Icons.phone),
            ),
            keyboardType: TextInputType.phone,
          ),

          const SizedBox(height: 24),

          // Social Media
          const Text('Social Media', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          TextField(
            controller: _instagramController,
            decoration: const InputDecoration(
              labelText: 'Instagram Handle',
              prefixIcon: Icon(Icons.camera_alt),
              hintText: '@yourshop',
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _facebookController,
            decoration: const InputDecoration(
              labelText: 'Facebook Page',
              prefixIcon: Icon(Icons.facebook),
              hintText: 'YourShopPage',
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _whatsappController,
            decoration: const InputDecoration(
              labelText: 'WhatsApp Business',
              prefixIcon: Icon(Icons.chat),
              hintText: '+234...',
            ),
            keyboardType: TextInputType.phone,
          ),

          const SizedBox(height: 24),

          // Bank Account
          const Text('Bank Account', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          TextField(
            controller: _bankNameController,
            decoration: const InputDecoration(
              labelText: 'Bank Name',
              prefixIcon: Icon(Icons.account_balance),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _accountNumberController,
            decoration: const InputDecoration(
              labelText: 'Account Number',
              prefixIcon: Icon(Icons.credit_card),
            ),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _accountNameController,
            decoration: const InputDecoration(
              labelText: 'Account Name',
              prefixIcon: Icon(Icons.person),
            ),
          ),

          const SizedBox(height: 32),

          ElevatedButton.icon(
            onPressed: _saveSettings,
            icon: const Icon(Icons.save),
            label: const Text('Save Branding'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ],
      ),
    );
  }
}
