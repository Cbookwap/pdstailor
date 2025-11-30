import '../entities/quote.dart';

abstract class QuoteRepository {
  Future<List<Quote>> getQuotes();
  Future<Quote?> getQuote(String id);
  Future<void> saveQuote(Quote quote);
  Future<void> deleteQuote(String id);
  Future<List<Quote>> getQuotesByCustomer(String customerId);
  Future<List<Quote>> getQuotesByStatus(QuoteStatus status);
  Future<void> updateQuoteStatus(String quoteId, QuoteStatus newStatus);
}
