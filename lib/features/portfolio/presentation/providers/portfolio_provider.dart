import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tailor_assistant/core/services/storage_service.dart';
import '../../data/repositories/portfolio_repository_impl.dart';
import '../../domain/entities/portfolio_item.dart';
import '../../domain/repositories/portfolio_repository.dart';

final portfolioRepositoryProvider = Provider<PortfolioRepository>((ref) {
  final box = ref.watch(portfolioBoxProvider);
  return PortfolioRepositoryImpl(box);
});

final portfolioListProvider =
    StateNotifierProvider<
      PortfolioListController,
      AsyncValue<List<PortfolioItem>>
    >((ref) {
      final repository = ref.watch(portfolioRepositoryProvider);
      return PortfolioListController(repository);
    });

class PortfolioListController
    extends StateNotifier<AsyncValue<List<PortfolioItem>>> {
  final PortfolioRepository _repository;

  PortfolioListController(this._repository)
    : super(const AsyncValue.loading()) {
    loadItems();
  }

  Future<void> loadItems() async {
    try {
      final items = await _repository.getPortfolioItems();
      state = AsyncValue.data(items);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addItem(PortfolioItem item) async {
    try {
      await _repository.savePortfolioItem(item);
      await loadItems();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateItem(PortfolioItem item) async {
    try {
      await _repository.savePortfolioItem(item);
      await loadItems();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteItem(String id) async {
    try {
      await _repository.deletePortfolioItem(id);
      await loadItems();
    } catch (e) {
      rethrow;
    }
  }
}
