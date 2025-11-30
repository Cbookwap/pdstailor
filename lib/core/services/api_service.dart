import 'package:flutter_riverpod/flutter_riverpod.dart';

class ApiService {
  final String? apiKey;

  ApiService({this.apiKey});

  Future<List<String>> fetchTrendingStyles(String query) async {
    // Mock implementation for demo purposes
    // In a real app, use Google Custom Search API or Pinterest API with the apiKey
    await Future.delayed(const Duration(seconds: 1));
    
    // Return some placeholder fashion images
    return List.generate(10, (index) => 'https://picsum.photos/400/600?random=$index&fashion');
  }
}

final apiServiceProvider = Provider<ApiService>((ref) {
  // TODO: Fetch API key from settings box
  // final box = Hive.box('settings');
  // final apiKey = box.get('api_key');
  return ApiService(apiKey: 'DEMO_KEY');
});
