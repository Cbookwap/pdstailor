import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tailor_assistant/core/theme/app_colors.dart';
import 'package:tailor_assistant/core/services/ai_quote_service.dart';
import 'package:tailor_assistant/features/settings/presentation/providers/settings_provider.dart';
import 'quotes_data.dart';

class QuotesCarousel extends ConsumerStatefulWidget {
  const QuotesCarousel({super.key});

  @override
  ConsumerState<QuotesCarousel> createState() => _QuotesCarouselState();
}

class _QuotesCarouselState extends ConsumerState<QuotesCarousel> {
  final PageController _pageController = PageController();
  final AIQuoteService _aiService = AIQuoteService();
  int _currentPage = 0;
  Timer? _timer;
  final Map<String, String> _aiQuotes = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    // We can't access ref in initState directly for reading, but we can schedule it
    // Or just rely on the build method to trigger a load if empty, but that's risky for async.
    // Better: use listen in build or just load once.
    // Actually, let's just wait for the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAIQuotes();
    });
    _startAutoScroll();
  }

  Future<void> _loadAIQuotes() async {
    // Get key from provider
    final settings = ref.read(settingsProvider);
    if (settings.openRouterApiKey != null) {
      _aiService.setApiKey(settings.openRouterApiKey!);
    }

    // Load AI quotes on init and cache them
    final prayer = await _aiService.generateDailyPrayer();
    final tip = await _aiService.generateBusinessTip();

    if (mounted) {
      setState(() {
        _aiQuotes['prayer'] = prayer;
        _aiQuotes['business'] = tip;
        _isLoading = false;
      });
    }
  }

  void _startAutoScroll() {
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (_currentPage < motivationalQuotes.length - 1) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }

      if (_pageController.hasClients) {
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  LinearGradient _getGradient(String gradientType) {
    switch (gradientType) {
      case 'purple':
        return const LinearGradient(
          colors: [Color(0xFF667eea), Color(0xFF764ba2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'blue':
        return const LinearGradient(
          colors: [Color(0xFF4facfe), Color(0xFF00f2fe)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'green':
        return const LinearGradient(
          colors: [Color(0xFF11998e), Color(0xFF38ef7d)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'orange':
        return const LinearGradient(
          colors: [Color(0xFFf093fb), Color(0xFFf5576c)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'pink':
        return const LinearGradient(
          colors: [Color(0xFFfa709a), Color(0xFFfee140)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'teal':
        return const LinearGradient(
          colors: [Color(0xFF3f2b96), Color(0xFFa8c0ff)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'indigo':
        return const LinearGradient(
          colors: [Color(0xFF4e54c8), Color(0xFF8f94fb)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      default:
        return LinearGradient(
          colors: [AppColors.primary, AppColors.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
    }
  }

  String _getQuoteText(Map<String, String> quote) {
    final isAI = quote['isAI'];
    if (isAI == 'prayer') {
      return _aiQuotes['prayer'] ?? 'Loading prayer...';
    } else if (isAI == 'business') {
      return _aiQuotes['business'] ?? 'Loading business tip...';
    }
    return quote['quote']!;
  }

  IconData _getIcon(Map<String, String> quote) {
    final isPromo = quote['isPromo'] == 'true';
    final isAI = quote['isAI'];

    if (isPromo) return Icons.rocket_launch;
    if (isAI == 'prayer') return Icons.volunteer_activism;
    if (isAI == 'business') return Icons.lightbulb;
    return Icons.format_quote;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SizedBox(
        height: 180,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 180,
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemCount: motivationalQuotes.length,
            itemBuilder: (context, index) {
              final quote = motivationalQuotes[index];
              final isPromo = quote['isPromo'] == 'true';
              final isAI = quote['isAI'] != null;

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: _getGradient(quote['gradient'] ?? 'purple'),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      // Decorative circles
                      Positioned(
                        top: -30,
                        right: -30,
                        child: Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.1),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: -20,
                        left: -20,
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.1),
                          ),
                        ),
                      ),
                      // Content
                      Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              _getIcon(quote),
                              color: Colors.white,
                              size: 32,
                            ),
                            const SizedBox(height: 12),
                            Expanded(
                              child: Center(
                                child: Text(
                                  _getQuoteText(quote),
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: isPromo ? 15 : (isAI ? 14 : 17),
                                    fontWeight: isPromo || isAI
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    height: 1.4,
                                  ),
                                  textAlign: isPromo
                                      ? TextAlign.center
                                      : TextAlign.left,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              isPromo
                                  ? quote['author']!
                                  : '- ${quote['author']}',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: isPromo ? 13 : 14,
                                fontWeight: FontWeight.w600,
                                fontStyle: isPromo || isAI
                                    ? FontStyle.normal
                                    : FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        // Page indicators
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            motivationalQuotes.length,
            (index) => AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: _currentPage == index ? 24 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: _currentPage == index
                    ? AppColors.primary
                    : Colors.grey.withOpacity(0.3),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
