import 'dart:io';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tailor_assistant/core/services/supabase_service.dart';
import '../../domain/entities/gallery_item.dart';
import '../../domain/repositories/gallery_repository.dart';
import '../models/gallery_item_model.dart';

class GalleryRepositoryImpl implements GalleryRepository {
  final Box<GalleryItemModel> _box;
  final SupabaseClient? _supabase;

  GalleryRepositoryImpl(this._box) : _supabase = SupabaseService().client;

  @override
  Future<List<GalleryItem>> getGalleryItems() async {
    // 1. Return local data first
    final localData = _box.values.map((e) => e.toEntity()).toList();

    // 2. Sync in background
    _syncFromSupabase();

    return localData;
  }

  Future<void> _syncFromSupabase() async {
    if (_supabase == null) return;

    try {
      final response = await _supabase.from('gallery_items').select();
      final List<dynamic> data = response as List<dynamic>;

      for (var item in data) {
        final cloudModel = GalleryItemModel.fromJson(item);

        // Check if we already have it locally
        if (_box.containsKey(cloudModel.id)) {
          final localModel = _box.get(cloudModel.id)!;
          // Update local model with cloud URL, but keep local path if valid
          // Actually, we should probably download the image if we don't have it,
          // but for now let's just update the metadata
          // If local path is empty (new install), we rely on imageUrl
          await _box.put(
            cloudModel.id,
            GalleryItemModel(
              id: cloudModel.id,
              imagePath: localModel.imagePath.isNotEmpty
                  ? localModel.imagePath
                  : '',
              imageUrl: cloudModel.imageUrl,
              category: cloudModel.category,
              description: cloudModel.description,
              tags: cloudModel.tags,
              createdAt: cloudModel.createdAt,
            ),
          );
        } else {
          // New item from cloud
          await _box.put(cloudModel.id, cloudModel);
        }
      }
    } catch (e) {
      print('Gallery Sync error: $e');
    }
  }

  @override
  Future<void> saveGalleryItem(GalleryItem item, File imageFile) async {
    final appDir = await getApplicationDocumentsDirectory();
    final fileName = '${item.id}${path.extension(imageFile.path)}';
    final savedImage = await imageFile.copy(
      path.join(appDir.path, 'gallery', fileName),
    );

    final model = GalleryItemModel(
      id: item.id,
      imagePath: savedImage.path,
      category: item.category,
      description: item.description,
      tags: item.tags,
      createdAt: item.createdAt,
    );

    // 1. Save locally
    await _box.put(item.id, model);

    // 2. Sync to cloud (Upload image then save record)
    _uploadAndSync(model, imageFile);
  }

  Future<void> _uploadAndSync(GalleryItemModel model, File imageFile) async {
    if (_supabase == null) return;

    try {
      final fileName = '${model.id}${path.extension(imageFile.path)}';
      final storagePath = 'gallery/$fileName';

      // Upload image
      await _supabase.storage
          .from('gallery')
          .upload(
            storagePath,
            imageFile,
            fileOptions: const FileOptions(upsert: true),
          );

      // Get Public URL
      final imageUrl = _supabase.storage
          .from('gallery')
          .getPublicUrl(storagePath);

      // Update DB
      final modelWithUrl = GalleryItemModel(
        id: model.id,
        imagePath: model.imagePath,
        imageUrl: imageUrl,
        category: model.category,
        description: model.description,
        tags: model.tags,
        createdAt: model.createdAt,
      );

      // Update local with URL
      await _box.put(model.id, modelWithUrl);

      // Upsert to Supabase DB
      await _supabase.from('gallery_items').upsert(modelWithUrl.toJson());
    } catch (e) {
      print('Gallery Upload error: $e');
    }
  }

  @override
  Future<void> deleteGalleryItem(String id) async {
    final model = _box.get(id);
    if (model != null) {
      // 1. Delete locally
      final file = File(model.imagePath);
      if (await file.exists()) {
        await file.delete();
      }
      await _box.delete(id);

      // 2. Delete from cloud
      if (_supabase != null) {
        try {
          // Delete from DB
          await _supabase.from('gallery_items').delete().eq('id', id);

          // Delete from Storage (optional, but good for cleanup)
          // We'd need the path, which we might not have easily unless we stored it or derived it
          // Assuming standard naming:
          // await _supabase!.storage.from('gallery').remove(['gallery/$id.jpg']);
        } catch (e) {
          print('Gallery Delete error: $e');
        }
      }
    }
  }

  @override
  Future<List<GalleryItem>> getGalleryItemsByCategory(String category) async {
    return _box.values
        .where((e) => e.category == category)
        .map((e) => e.toEntity())
        .toList();
  }
}
