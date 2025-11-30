import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tailor_assistant/core/services/supabase_service.dart';
import '../../domain/entities/portfolio_item.dart';
import '../../domain/repositories/portfolio_repository.dart';
import '../models/portfolio_item_model.dart';

class PortfolioRepositoryImpl implements PortfolioRepository {
  final Box<PortfolioItemModel> _box;
  final SupabaseClient? _supabase;

  PortfolioRepositoryImpl(this._box) : _supabase = SupabaseService().client;

  @override
  Future<List<PortfolioItem>> getPortfolioItems() async {
    final localData = _box.values.map((e) => e.toEntity()).toList();
    _syncFromSupabase();
    return localData;
  }

  Future<void> _syncFromSupabase() async {
    if (_supabase == null) return;

    try {
      final response = await _supabase.from('portfolio_items').select();
      final List<dynamic> data = response as List<dynamic>;

      for (var item in data) {
        final model = PortfolioItemModel.fromJson(item);
        await _box.put(model.id, model);
      }
    } catch (e) {
      // Silent fail
    }
  }

  @override
  Future<PortfolioItem?> getPortfolioItem(String id) async {
    final model = _box.get(id);
    return model?.toEntity();
  }

  @override
  Future<void> savePortfolioItem(PortfolioItem item) async {
    final model = PortfolioItemModel.fromEntity(item);
    await _box.put(item.id, model);

    if (_supabase != null) {
      try {
        await _supabase.from('portfolio_items').upsert(model.toJson());
      } catch (e) {
        // Queue for sync
      }
    }
  }

  @override
  Future<void> deletePortfolioItem(String id) async {
    await _box.delete(id);

    if (_supabase != null) {
      try {
        await _supabase.from('portfolio_items').delete().eq('id', id);
      } catch (e) {
        // Queue for sync
      }
    }
  }

  @override
  Future<List<PortfolioItem>> getPublicPortfolioItems() async {
    return _box.values
        .where((e) => e.isPublic)
        .map((e) => e.toEntity())
        .toList();
  }

  @override
  Future<List<PortfolioItem>> getPortfolioItemsByCategory(
    String category,
  ) async {
    return _box.values
        .where((e) => e.styleCategory == category)
        .map((e) => e.toEntity())
        .toList();
  }
}
