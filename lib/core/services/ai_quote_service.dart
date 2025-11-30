import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AIQuoteService {
  static const String _baseUrl =
      'https://openrouter.ai/api/v1/chat/completions';

  String? _apiKey;

  void setApiKey(String key) {
    _apiKey = key;
  }

  /// Get API key with priority: .env file > app settings
  String? _getApiKey() {
    // Priority 1: Check .env file
    final envKey = dotenv.env['OPENROUTER_API_KEY'];
    if (envKey != null && envKey.isNotEmpty) {
      return envKey;
    }

    // Priority 2: Use app settings (set via setApiKey)
    return _apiKey;
  }

  Future<String> generateDailyPrayer() async {
    final apiKey = _getApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      return 'Lord, grant me wisdom in my work today. May my hands create beauty and my service bring joy to others. Guide my business decisions and bless the work of my hands. Amen.';
    }

    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
          'HTTP-Referer': 'https://peculiarcouture.app',
        },
        body: jsonEncode({
          'model': 'meta-llama/llama-3.2-3b-instruct:free',
          'messages': [
            {
              'role': 'user',
              'content':
                  'Write a short, powerful prayer for success in business (max 40 words). Focus on wisdom, guidance, and blessing in work.',
            },
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'].trim();
      } else {
        return _getFallbackPrayer();
      }
    } catch (e) {
      return _getFallbackPrayer();
    }
  }

  Future<String> generateBusinessTip() async {
    final apiKey = _getApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      return 'Focus on customer satisfaction: Happy customers become loyal ambassadors. Listen to feedback, deliver quality, and always exceed expectations. Your reputation is your greatest asset.';
    }

    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
          'HTTP-Referer': 'https://peculiarcouture.app',
        },
        body: jsonEncode({
          'model': 'meta-llama/llama-3.2-3b-instruct:free',
          'messages': [
            {
              'role': 'user',
              'content':
                  'Give one practical business success tip (max 50 words). Make it actionable and universally applicable to any business.',
            },
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'].trim();
      } else {
        return _getFallbackTip();
      }
    } catch (e) {
      return _getFallbackTip();
    }
  }

  String _getFallbackPrayer() {
    final prayers = [
      'Father, bless my work today. Grant me wisdom to serve well and prosper. May my efforts bring glory to Your name. Amen.',
      'Lord, guide my hands and mind in business. Let integrity lead my decisions and success follow Your will. Amen.',
      'Heavenly Father, thank You for this opportunity. Bless my hustle, expand my vision, and favor my endeavors. Amen.',
    ];
    return prayers[DateTime.now().day % prayers.length];
  }

  String _getFallbackTip() {
    final tips = [
      'Build relationships, not just transactions. People remember how you made them feel long after they forget the price.',
      'Track your numbers daily. You can\'t improve what you don\'t measure. Know your profits, expenses, and customer retention.',
      'Invest in yourself. Read books, take courses, and learn from failures. Your growth is your business\'s growth.',
      'Deliver more than promised. Under-promise and over-deliver builds trust and creates raving fans.',
    ];
    return tips[DateTime.now().day % tips.length];
  }
}
