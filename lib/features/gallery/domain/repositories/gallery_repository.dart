import '../entities/gallery_item.dart';
import 'dart:io';

abstract class GalleryRepository {
  Future<List<GalleryItem>> getGalleryItems();
  Future<void> saveGalleryItem(GalleryItem item, File imageFile);
  Future<void> deleteGalleryItem(String id);
  Future<List<GalleryItem>> getGalleryItemsByCategory(String category);
}
