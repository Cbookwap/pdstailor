import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tailor_assistant/core/services/storage_service.dart';
import '../../data/repositories/quote_repository_impl.dart';
import '../../domain/entities/quote.dart';
import '../../domain/repositories/quote_repository.dart';

final quoteRepositoryProvider = Provider<QuoteRepository>((ref) {
  final box = ref.watch(quoteBoxProvider);
  return QuoteRepositoryImpl(box);
});

final quoteListProvider =
    StateNotifierProvider<QuoteListController, AsyncValue<List<Quote>>>((ref) {
      final repository = ref.watch(quoteRepositoryProvider);
      return QuoteListController(repository);
    });

class QuoteListController extends StateNotifier<AsyncValue<List<Quote>>> {
  final QuoteRepository _repository;

  QuoteListController(this._repository) : super(const AsyncValue.loading()) {
    loadQuotes();
  }

  Future<void> loadQuotes() async {
    try {
      final quotes = await _repository.getQuotes();
      state = AsyncValue.data(quotes);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addQuote(Quote quote) async {
    try {
      await _repository.saveQuote(quote);
      await loadQuotes();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateQuote(Quote quote) async {
    try {
      await _repository.saveQuote(quote);
      await loadQuotes();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteQuote(String id) async {
    try {
      await _repository.deleteQuote(id);
      await loadQuotes();
    } catch (e) {
      rethrow;
    }
  }
}
