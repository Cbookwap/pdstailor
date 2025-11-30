import '../entities/portfolio_item.dart';

abstract class PortfolioRepository {
  Future<List<PortfolioItem>> getPortfolioItems();
  Future<PortfolioItem?> getPortfolioItem(String id);
  Future<void> savePortfolioItem(PortfolioItem item);
  Future<void> deletePortfolioItem(String id);
  Future<List<PortfolioItem>> getPublicPortfolioItems();
  Future<List<PortfolioItem>> getPortfolioItemsByCategory(String category);
}
