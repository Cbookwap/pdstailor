import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AIFashionService {
  static const String _baseUrl =
      'https://openrouter.ai/api/v1/chat/completions';

  String? _apiKey;

  void setApiKey(String key) {
    _apiKey = key;
  }

  /// Get API key with priority: .env file > app settings
  String? _getApiKey() {
    final envKey = dotenv.env['OPENROUTER_API_KEY'];
    if (envKey != null && envKey.isNotEmpty) {
      return envKey;
    }
    return _apiKey;
  }

  Future<String> _makeAIRequest(
    String prompt, {
    String model = 'meta-llama/llama-3.2-3b-instruct:free',
  }) async {
    final apiKey = _getApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('No API key configured');
    }

    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
        'HTTP-Referer': 'https://peculiarcouture.app',
      },
      body: jsonEncode({
        'model': model,
        'messages': [
          {'role': 'user', 'content': prompt},
        ],
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['choices'][0]['message']['content'].trim();
    } else {
      throw Exception('AI request failed: ${response.statusCode}');
    }
  }

  // Fashion Advisor Features
  Future<String> getColorMatchingSuggestions(String baseColor) async {
    final prompt =
        '''As a professional fashion color consultant, suggest 5 colors that perfectly match with $baseColor. 
For each color, explain why it works well. Keep it concise and practical for tailors.
Format: Color Name - Why it works (one sentence each)''';

    return await _makeAIRequest(prompt);
  }

  Future<String> generateColorPalette(String occasion, String season) async {
    final prompt =
        '''Create a stunning 5-color palette for $occasion during $season season.
List each color with its hex code and explain the mood it creates.
Format: Color Name (#HEX) - Mood/Effect (one sentence each)''';

    return await _makeAIRequest(prompt);
  }

  Future<String> solveTailoringProblem(String problem) async {
    final prompt =
        '''As an expert tailor, provide a practical solution to this tailoring problem: "$problem"
Give step-by-step instructions that are clear and actionable. Keep it under 150 words.''';

    return await _makeAIRequest(prompt);
  }

  Future<String> explainStyle(String styleName) async {
    final prompt =
        '''Explain the "$styleName" fashion style in simple, easy-to-understand terms.
Cover: What it is, key characteristics, best occasions, and 3 quick styling tips.
Keep it under 120 words and make it practical for tailors.''';

    return await _makeAIRequest(prompt);
  }

  // Funny Critique Feature
  Future<Map<String, String>> generateFunnyCritique(
    String jobDescription,
  ) async {
    final prompt =
        '''You're a hilarious fashion critic reviewing a completed tailoring job: "$jobDescription"
Give:
1. A funny rating out of 10 (be creative with the scale, e.g., "8.5 Beyoncés out of 10")
2. Three witty, humorous comments (each 15-20 words)
3. A funny closing remark

Keep it light-hearted, positive, and entertaining. Format as JSON:
{"rating": "...", "comments": ["...", "...", "..."], "closing": "..."}''';

    try {
      final response = await _makeAIRequest(prompt);
      // Try to parse as JSON, if fails, create structured response
      try {
        final data = jsonDecode(response);
        return {
          'rating': data['rating'] ?? '10/10',
          'comment1': data['comments']?[0] ?? '',
          'comment2': data['comments']?[1] ?? '',
          'comment3': data['comments']?[2] ?? '',
          'closing': data['closing'] ?? '',
        };
      } catch (e) {
        // If JSON parsing fails, return the raw response formatted
        return {
          'rating': '10/10 Fabulous!',
          'comment1': response.split('\n').first,
          'comment2': '',
          'comment3': '',
          'closing': 'Keep up the amazing work!',
        };
      }
    } catch (e) {
      return {
        'rating': '10/10 Spectacular!',
        'comment1': 'This outfit is so fire, firefighters are jealous!',
        'comment2': 'The stitching is tighter than my budget after payday!',
        'comment3': 'If fashion was a crime, you\'d be serving life!',
        'closing': 'Absolutely legendary work! 🔥',
      };
    }
  }

  // Copy Writer Feature
  Future<String> generateSocialMediaCopy({
    required String shopName,
    String? address,
    String? phoneNumber,
  }) async {
    final now = DateTime.now();
    final month = now.month;
    final day = now.day;

    // Determine season and upcoming events
    String seasonalContext = _getSeasonalContext(month, day);

    // Randomly decide whether to include contact info
    final includeAddress =
        address != null && address.isNotEmpty && (now.second % 3 == 0);
    final includePhone =
        phoneNumber != null && phoneNumber.isNotEmpty && (now.second % 2 == 0);

    final contactInfo = [];
    if (includeAddress) contactInfo.add('Visit us at $address');
    if (includePhone) contactInfo.add('Call $phoneNumber');

    final prompt =
        '''Write highly converting social media copy for "$shopName", a tailoring business.

Context: $seasonalContext

Requirements:
- 2 paragraphs, 4-5 sentences each
- Start with a powerful hook that grabs attention
- Include emotional appeal and urgency
- Highlight quality, craftsmanship, and customer satisfaction
- Use persuasive language that drives action
- MUST mention "$shopName" naturally
${contactInfo.isNotEmpty ? '- Include: ${contactInfo.join(', ')}' : ''}
- Make it feel authentic, not salesy
- Use emojis sparingly (2-3 max)

Write copy that makes people want to visit the shop TODAY.''';

    return await _makeAIRequest(prompt);
  }

  String _getSeasonalContext(int month, int day) {
    // Christmas season
    if (month == 12 || (month == 11 && day > 20)) {
      return 'Christmas is approaching! People need festive outfits for parties and celebrations.';
    }

    // New Year
    if (month == 1 && day < 15) {
      return 'New Year, new wardrobe! People are looking for fresh styles to start the year right.';
    }

    // Valentine's
    if (month == 2 && day < 20) {
      return 'Valentine\'s Day is coming! Couples want to look their best for romantic dates.';
    }

    // Easter (approximate)
    if (month == 3 || month == 4) {
      return 'Easter season! Families are shopping for elegant church outfits and celebration wear.';
    }

    // Back to school
    if (month == 9 || (month == 8 && day > 15)) {
      return 'Back to school season! Parents are getting uniforms and smart casual wear for their kids.';
    }

    // Wedding season
    if (month >= 5 && month <= 7) {
      return 'Wedding season is here! People need stunning outfits for ceremonies and receptions.';
    }

    // General seasons
    if (month >= 6 && month <= 8) {
      return 'Summer vibes! Light, breathable fabrics and vibrant colors are in demand.';
    }

    if (month >= 11 || month <= 2) {
      return 'Cool season! Customers want stylish, comfortable outfits for the weather.';
    }

    return 'Perfect time for a wardrobe refresh! Customers are looking for quality tailoring.';
  }
}
