import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:tailor_assistant/core/domain/app_settings.dart';

final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  return SettingsNotifier();
});

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier() : super(AppSettings()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final box = await Hive.openBox('settings');
    state = AppSettings(
      shopName: box.get('shopName', defaultValue: 'Peculiar Couture'),
      shopLogo: box.get('shopLogo'),
      shopAddress: box.get('shopAddress'),
      phoneContact: box.get('phoneContact'),
      instagramHandle: box.get('instagram'),
      facebookPage: box.get('facebook'),
      whatsappBusiness: box.get('whatsappBusiness'),
      bankAccountNumber: box.get('bankAccountNumber'),
      bankName: box.get('bankName'),
      accountName: box.get('accountName'),
      isDarkMode: box.get('isDarkMode', defaultValue: false),
      openRouterApiKey: box.get('openRouterApiKey'),
      pixabayApiKey: box.get('pixabayApiKey'),
      pexelsApiKey: box.get('pexelsApiKey'),
      unsplashApiKey: box.get('unsplashApiKey'),
      googleApiKey: box.get('googleApiKey'),
      googleCx: box.get('googleCx'),
    );
  }

  Future<void> refresh() async {
    await _loadSettings();
  }
}
