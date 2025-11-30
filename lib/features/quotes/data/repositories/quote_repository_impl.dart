import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tailor_assistant/core/services/supabase_service.dart';
import '../../domain/entities/quote.dart';
import '../../domain/repositories/quote_repository.dart';
import '../models/quote_model.dart';

class QuoteRepositoryImpl implements QuoteRepository {
  final Box<QuoteModel> _box;
  final SupabaseClient? _supabase;

  QuoteRepositoryImpl(this._box) : _supabase = SupabaseService().client;

  @override
  Future<List<Quote>> getQuotes() async {
    final localData = _box.values.map((e) => e.toEntity()).toList();
    _syncFromSupabase();
    return localData;
  }

  Future<void> _syncFromSupabase() async {
    if (_supabase == null) return;

    try {
      final response = await _supabase.from('quotes').select();
      final List<dynamic> data = response as List<dynamic>;

      for (var item in data) {
        final model = QuoteModel.fromJson(item);
        await _box.put(model.id, model);
      }
    } catch (e) {
      // Silent fail
    }
  }

  @override
  Future<Quote?> getQuote(String id) async {
    final model = _box.get(id);
    return model?.toEntity();
  }

  @override
  Future<void> saveQuote(Quote quote) async {
    final model = QuoteModel.fromEntity(quote);
    await _box.put(quote.id, model);

    if (_supabase != null) {
      try {
        await _supabase.from('quotes').upsert(model.toJson());
      } catch (e) {
        // Queue for sync
      }
    }
  }

  @override
  Future<void> deleteQuote(String id) async {
    await _box.delete(id);

    if (_supabase != null) {
      try {
        await _supabase.from('quotes').delete().eq('id', id);
      } catch (e) {
        // Queue for sync
      }
    }
  }

  @override
  Future<List<Quote>> getQuotesByCustomer(String customerId) async {
    return _box.values
        .where((e) => e.customerId == customerId)
        .map((e) => e.toEntity())
        .toList();
  }

  @override
  Future<List<Quote>> getQuotesByStatus(QuoteStatus status) async {
    final statusString = status.name;
    return _box.values
        .where((e) => e.status == statusString)
        .map((e) => e.toEntity())
        .toList();
  }

  @override
  Future<void> updateQuoteStatus(String quoteId, QuoteStatus newStatus) async {
    final quote = await getQuote(quoteId);
    if (quote == null) return;

    final updated = quote.copyWith(
      status: newStatus,
      updatedAt: DateTime.now(),
    );

    await saveQuote(updated);
  }
}
