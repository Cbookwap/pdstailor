import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tailor_assistant/core/services/storage_service.dart';
import 'package:tailor_assistant/features/gallery/data/repositories/gallery_repository_impl.dart';
import 'package:tailor_assistant/features/gallery/domain/entities/gallery_item.dart';
import 'package:tailor_assistant/features/gallery/domain/repositories/gallery_repository.dart';

final galleryRepositoryProvider = Provider<GalleryRepository>((ref) {
  final box = ref.watch(galleryBoxProvider);
  return GalleryRepositoryImpl(box);
});

final galleryListProvider = StateNotifierProvider<GalleryListController, AsyncValue<List<GalleryItem>>>((ref) {
  final repository = ref.watch(galleryRepositoryProvider);
  return GalleryListController(repository);
});

class GalleryListController extends StateNotifier<AsyncValue<List<GalleryItem>>> {
  final GalleryRepository _repository;

  GalleryListController(this._repository) : super(const AsyncValue.loading()) {
    loadGallery();
  }

  Future<void> loadGallery() async {
    try {
      final items = await _repository.getGalleryItems();
      state = AsyncValue.data(items);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addGalleryItem(GalleryItem item, File imageFile) async {
    try {
      await _repository.saveGalleryItem(item, imageFile);
      await loadGallery();
    } catch (e) {
      // Handle error
    }
  }

  Future<void> deleteGalleryItem(String id) async {
    try {
      await _repository.deleteGalleryItem(id);
      await loadGallery();
    } catch (e) {
      // Handle error
    }
  }
}
