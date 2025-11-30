class AppSettings {
  final String shopName;
  final String? shopLogo;
  final String? shopAddress;
  final String? phoneContact;
  final String? instagramHandle;
  final String? facebookPage;
  final String? whatsappBusiness;
  final String? bankAccountNumber;
  final String? bankName;
  final String? accountName;
  final String? shopTagline;
  final bool isDarkMode;
  
  // API Keys
  final String? openRouterApiKey;
  final String? pixabayApiKey;
  final String? pexelsApiKey;
  final String? unsplashApiKey;
  final String? googleApiKey;
  final String? googleCx;
  
  // Supabase
  final String? supabaseUrl;
  final String? supabaseAnonKey;

  AppSettings({
    this.shopName = 'Peculiar Couture',
    this.shopLogo,
    this.shopAddress,
    this.phoneContact,
    this.instagramHandle,
    this.facebookPage,
    this.whatsappBusiness,
    this.bankAccountNumber,
    this.bankName,
    this.accountName,
    this.shopTagline = 'Your Tailor Assistant',
    this.isDarkMode = false,
    this.openRouterApiKey,
    this.pixabayApiKey,
    this.pexelsApiKey,
    this.unsplashApiKey,
    this.googleApiKey,
    this.googleCx,
    this.supabaseUrl = 'https://olxntvxkcsozokdaxduz.supabase.co',
    this.supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9seG50dnhrY3Nvem9rZGF4ZHV6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQ0Mjg4ODQsImV4cCI6MjA4MDAwNDg4NH0.MtlAlclihN_Q20dKhjck6n1DS2cwD16VKbXWPxadD2k',
  });

  AppSettings copyWith({
    String? shopName,
    String? shopLogo,
    String? shopAddress,
    String? phoneContact,
    String? instagramHandle,
    String? facebookPage,
    String? whatsappBusiness,
    String? bankAccountNumber,
    String? bankName,
    String? accountName,
    String? shopTagline,
    bool? isDarkMode,
    String? openRouterApiKey,
    String? pixabayApiKey,
    String? pexelsApiKey,
    String? unsplashApiKey,
    String? googleApiKey,
    String? googleCx,
    String? supabaseUrl,
    String? supabaseAnonKey,
  }) {
    return AppSettings(
      shopName: shopName ?? this.shopName,
      shopLogo: shopLogo ?? this.shopLogo,
      shopAddress: shopAddress ?? this.shopAddress,
      phoneContact: phoneContact ?? this.phoneContact,
      instagramHandle: instagramHandle ?? this.instagramHandle,
      facebookPage: facebookPage ?? this.facebookPage,
      whatsappBusiness: whatsappBusiness ?? this.whatsappBusiness,
      bankAccountNumber: bankAccountNumber ?? this.bankAccountNumber,
      bankName: bankName ?? this.bankName,
      accountName: accountName ?? this.accountName,
      shopTagline: shopTagline ?? this.shopTagline,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      openRouterApiKey: openRouterApiKey ?? this.openRouterApiKey,
      pixabayApiKey: pixabayApiKey ?? this.pixabayApiKey,
      pexelsApiKey: pexelsApiKey ?? this.pexelsApiKey,
      unsplashApiKey: unsplashApiKey ?? this.unsplashApiKey,
      googleApiKey: googleApiKey ?? this.googleApiKey,
      googleCx: googleCx ?? this.googleCx,
      supabaseUrl: supabaseUrl ?? this.supabaseUrl,
      supabaseAnonKey: supabaseAnonKey ?? this.supabaseAnonKey,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'shopName': shopName,
      'shopLogo': shopLogo,
      'shopAddress': shopAddress,
      'phoneContact': phoneContact,
      'instagramHandle': instagramHandle,
      'facebookPage': facebookPage,
      'whatsappBusiness': whatsappBusiness,
      'bankAccountNumber': bankAccountNumber,
      'bankName': bankName,
      'accountName': accountName,
      'shopTagline': shopTagline,
      'isDarkMode': isDarkMode,
      'openRouterApiKey': openRouterApiKey,
      'pixabayApiKey': pixabayApiKey,
      'pexelsApiKey': pexelsApiKey,
      'unsplashApiKey': unsplashApiKey,
      'googleApiKey': googleApiKey,
      'googleCx': googleCx,
      'supabaseUrl': supabaseUrl,
      'supabaseAnonKey': supabaseAnonKey,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      shopName: json['shopName'] ?? 'Peculiar Couture',
      shopLogo: json['shopLogo'],
      shopAddress: json['shopAddress'],
      phoneContact: json['phoneContact'],
      instagramHandle: json['instagramHandle'],
      facebookPage: json['facebookPage'],
      whatsappBusiness: json['whatsappBusiness'],
      bankAccountNumber: json['bankAccountNumber'],
      bankName: json['bankName'],
      accountName: json['accountName'],
      shopTagline: json['shopTagline'] ?? 'Your Tailor Assistant',
      isDarkMode: json['isDarkMode'] ?? false,
      openRouterApiKey: json['openRouterApiKey'],
      pixabayApiKey: json['pixabayApiKey'],
      pexelsApiKey: json['pexelsApiKey'],
      unsplashApiKey: json['unsplashApiKey'],
      googleApiKey: json['googleApiKey'],
      googleCx: json['googleCx'],
      supabaseUrl: json['supabaseUrl'] ?? 'https://olxntvxkcsozokdaxduz.supabase.co',
      supabaseAnonKey: json['supabaseAnonKey'] ?? 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9seG50dnhrY3Nvem9rZGF4ZHV6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQ0Mjg4ODQsImV4cCI6MjA4MDAwNDg4NH0.MtlAlclihN_Q20dKhjck6n1DS2cwD16VKbXWPxadD2k',
    );
  }
}
