import 'dart:convert';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:tailor_assistant/features/inspiration/domain/entities/fashion_image.dart';

class ImageRepository {
  // Fallback keywords for Nigerian fashion
  final List<String> _fallbackKeywords = [
    'nigerian fashion',
    'ankara styles',
    'aso ebi styles',
    'african dresses',
    'senator wear men',
    'african fashion trends',
    'lagos fashion',
    'modern african print',
  ];

  Future<List<FashionImage>> fetchImages(String query) async {
    final box = await Hive.openBox('settings');
    
    // API Keys
    final pixabayKey = box.get('pixabayApiKey');
    final pexelsKey = box.get('pexelsApiKey');
    final unsplashKey = box.get('unsplashApiKey');
    final googleKey = box.get('googleApiKey');
    final googleCx = box.get('googleCx');

    List<FashionImage> images = [];

    // 1. Try Pixabay (High limit: 5000/hour usually, but user said 200/hour?)
    if (pixabayKey != null && pixabayKey.isNotEmpty) {
      try {
        images = await _fetchPixabay(pixabayKey, query);
        if (images.isNotEmpty) return images;
      } catch (e) {
        print('Pixabay error: $e');
      }
    }

    // 2. Try Pexels (200/hour)
    if (pexelsKey != null && pexelsKey.isNotEmpty) {
      try {
        images = await _fetchPexels(pexelsKey, query);
        if (images.isNotEmpty) return images;
      } catch (e) {
        print('Pexels error: $e');
      }
    }

    // 3. Try Unsplash (50/hour)
    if (unsplashKey != null && unsplashKey.isNotEmpty) {
      try {
        images = await _fetchUnsplash(unsplashKey, query);
        if (images.isNotEmpty) return images;
      } catch (e) {
        print('Unsplash error: $e');
      }
    }

    // 4. Try Google Custom Search (100/day)
    if (googleKey != null && googleKey.isNotEmpty && googleCx != null && googleCx.isNotEmpty) {
      try {
        images = await _fetchGoogle(googleKey, googleCx, query);
        if (images.isNotEmpty) return images;
      } catch (e) {
        print('Google error: $e');
      }
    }

    return [];
  }

  Future<List<FashionImage>> _fetchPixabay(String key, String query) async {
    final url = Uri.parse('https://pixabay.com/api/?key=$key&q=${Uri.encodeComponent(query)}&image_type=photo&per_page=40');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return (data['hits'] as List).map((item) => FashionImage(
        imageUrl: item['largeImageURL'],
        thumbnailUrl: item['webformatURL'],
        source: 'Pixabay',
        width: item['imageWidth'],
        height: item['imageHeight'],
        title: item['tags'],
      )).toList();
    }
    return [];
  }

  Future<List<FashionImage>> _fetchPexels(String key, String query) async {
    final url = Uri.parse('https://api.pexels.com/v1/search?query=${Uri.encodeComponent(query)}&per_page=40');
    final response = await http.get(url, headers: {'Authorization': key});

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return (data['photos'] as List).map((item) => FashionImage(
        imageUrl: item['src']['large2x'],
        thumbnailUrl: item['src']['medium'],
        source: 'Pexels',
        width: item['width'],
        height: item['height'],
        title: item['alt'],
      )).toList();
    }
    return [];
  }

  Future<List<FashionImage>> _fetchUnsplash(String key, String query) async {
    final url = Uri.parse('https://api.unsplash.com/search/photos?query=${Uri.encodeComponent(query)}&per_page=30&client_id=$key');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return (data['results'] as List).map((item) => FashionImage(
        imageUrl: item['urls']['regular'],
        thumbnailUrl: item['urls']['small'],
        source: 'Unsplash',
        width: item['width'],
        height: item['height'],
        title: item['description'] ?? item['alt_description'],
      )).toList();
    }
    return [];
  }

  Future<List<FashionImage>> _fetchGoogle(String key, String cx, String query) async {
    final url = Uri.parse('https://customsearch.googleapis.com/customsearch/v1?key=$key&cx=$cx&q=${Uri.encodeComponent(query)}&searchType=image&num=10');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['items'] == null) return [];
      
      return (data['items'] as List).map((item) => FashionImage(
        imageUrl: item['link'],
        thumbnailUrl: item['image']['thumbnailLink'] ?? item['link'],
        source: 'Google',
        width: item['image']['width'] ?? 0,
        height: item['image']['height'] ?? 0,
        title: item['title'],
      )).toList();
    }
    return [];
  }
  
  String getRandomKeyword() {
    return _fallbackKeywords[Random().nextInt(_fallbackKeywords.length)];
  }
}

final imageRepositoryProvider = Provider((ref) => ImageRepository());
