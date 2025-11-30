import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../domain/entities/quote.dart';
import '../presentation/providers/quote_provider.dart';
import 'add_quote_screen.dart';
import 'quote_details_screen.dart';

class QuotesListScreen extends ConsumerStatefulWidget {
  const QuotesListScreen({super.key});

  @override
  ConsumerState<QuotesListScreen> createState() => _QuotesListScreenState();
}

class _QuotesListScreenState extends ConsumerState<QuotesListScreen> {
  String _selectedStatus = 'all';
  List<Quote> _quotes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadQuotes();
  }

  Future<void> _loadQuotes() async {
    setState(() => _isLoading = true);
    try {
      final quotes = await ref.read(quoteRepositoryProvider).getQuotes();
      if (mounted) {
        setState(() {
          _quotes = quotes;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading quotes: $e')));
      }
    }
  }

  List<Quote> get _filteredQuotes {
    if (_selectedStatus == 'all') return _quotes;
    final statusMap = {
      'draft': QuoteStatus.draft,
      'sent': QuoteStatus.sent,
      'accepted': QuoteStatus.accepted,
      'rejected': QuoteStatus.rejected,
      'expired': QuoteStatus.expired,
    };
    return _quotes
        .where((q) => q.status == statusMap[_selectedStatus])
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quotes'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadQuotes),
        ],
      ),
      body: Column(
        children: [
          _buildStatusFilter(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredQuotes.isEmpty
                ? _buildEmptyState()
                : _buildQuotesList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddQuoteScreen()),
          );
          _loadQuotes();
        },
        icon: const Icon(Icons.add),
        label: const Text('New Quote'),
      ),
    );
  }

  Widget _buildStatusFilter() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildFilterChip('All', 'all', _quotes.length),
            _buildFilterChip(
              'Draft',
              'draft',
              _quotes.where((q) => q.status == QuoteStatus.draft).length,
            ),
            _buildFilterChip(
              'Sent',
              'sent',
              _quotes.where((q) => q.status == QuoteStatus.sent).length,
            ),
            _buildFilterChip(
              'Accepted',
              'accepted',
              _quotes.where((q) => q.status == QuoteStatus.accepted).length,
            ),
            _buildFilterChip(
              'Rejected',
              'rejected',
              _quotes.where((q) => q.status == QuoteStatus.rejected).length,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String value, int count) {
    final isSelected = _selectedStatus == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text('$label ($count)'),
        selected: isSelected,
        onSelected: (selected) {
          setState(() => _selectedStatus = value);
        },
        backgroundColor: Colors.grey[200],
        selectedColor: AppColors.primary.withValues(alpha: 0.2),
        checkmarkColor: AppColors.primary,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.description_outlined, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No quotes found',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            'Create your first quote',
            style: TextStyle(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildQuotesList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _filteredQuotes.length,
      itemBuilder: (context, index) {
        final quote = _filteredQuotes[index];
        return _buildQuoteCard(quote);
      },
    );
  }

  Widget _buildQuoteCard(Quote quote) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => QuoteDetailsScreen(quoteId: quote.id),
            ),
          );
          _loadQuotes();
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    quote.quoteNumber ?? 'N/A',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  _buildStatusBadge(quote.status),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Customer ID: ${quote.customerId.substring(0, 8)}...',
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '₦${quote.total.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  Text(
                    DateFormat('MMM dd, yyyy').format(quote.createdAt),
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                ],
              ),
              if (quote.validUntil != null) ...[
                const SizedBox(height: 4),
                Text(
                  'Valid until: ${DateFormat('MMM dd, yyyy').format(quote.validUntil!)}',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(QuoteStatus status) {
    Color color;
    String label;
    switch (status) {
      case QuoteStatus.draft:
        color = Colors.grey;
        label = 'DRAFT';
        break;
      case QuoteStatus.sent:
        color = Colors.blue;
        label = 'SENT';
        break;
      case QuoteStatus.accepted:
        color = Colors.green;
        label = 'ACCEPTED';
        break;
      case QuoteStatus.rejected:
        color = Colors.red;
        label = 'REJECTED';
        break;
      case QuoteStatus.expired:
        color = Colors.orange;
        label = 'EXPIRED';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
