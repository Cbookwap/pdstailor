import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tailor_assistant/core/services/ai_fashion_service.dart';
import 'package:tailor_assistant/core/theme/app_colors.dart';

class AIFashionAdvisorScreen extends StatefulWidget {
  const AIFashionAdvisorScreen({super.key});

  @override
  State<AIFashionAdvisorScreen> createState() => _AIFashionAdvisorScreenState();
}

class _AIFashionAdvisorScreenState extends State<AIFashionAdvisorScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final AIFashionService _aiService = AIFashionService();

  // Controllers
  final _colorController = TextEditingController();
  final _occasionController = TextEditingController();
  final _seasonController = TextEditingController();
  final _problemController = TextEditingController();
  final _styleController = TextEditingController();

  // State
  String? _result;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _colorController.dispose();
    _occasionController.dispose();
    _seasonController.dispose();
    _problemController.dispose();
    _styleController.dispose();
    super.dispose();
  }

  Future<void> _getColorMatching() async {
    if (_colorController.text.isEmpty) {
      _showError('Please enter a color');
      return;
    }

    setState(() {
      _isLoading = true;
      _result = null;
    });

    try {
      final result = await _aiService.getColorMatchingSuggestions(
        _colorController.text,
      );
      setState(() => _result = result);
    } catch (e) {
      _showError('Failed to get suggestions. Check your API key in settings.');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _generatePalette() async {
    if (_occasionController.text.isEmpty || _seasonController.text.isEmpty) {
      _showError('Please fill in both occasion and season');
      return;
    }

    setState(() {
      _isLoading = true;
      _result = null;
    });

    try {
      final result = await _aiService.generateColorPalette(
        _occasionController.text,
        _seasonController.text,
      );
      setState(() => _result = result);
    } catch (e) {
      _showError('Failed to generate palette. Check your API key in settings.');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _solveProblem() async {
    if (_problemController.text.isEmpty) {
      _showError('Please describe the problem');
      return;
    }

    setState(() {
      _isLoading = true;
      _result = null;
    });

    try {
      final result = await _aiService.solveTailoringProblem(
        _problemController.text,
      );
      setState(() => _result = result);
    } catch (e) {
      _showError('Failed to get solution. Check your API key in settings.');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _explainStyle() async {
    if (_styleController.text.isEmpty) {
      _showError('Please enter a style name');
      return;
    }

    setState(() {
      _isLoading = true;
      _result = null;
    });

    try {
      final result = await _aiService.explainStyle(_styleController.text);
      setState(() => _result = result);
    } catch (e) {
      _showError('Failed to explain style. Check your API key in settings.');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _copyToClipboard() {
    if (_result != null) {
      Clipboard.setData(ClipboardData(text: _result!));
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Copied to clipboard!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Fashion Advisor'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(icon: Icon(Icons.palette), text: 'Color Match'),
            Tab(icon: Icon(Icons.color_lens), text: 'Palette'),
            Tab(icon: Icon(Icons.build), text: 'Problems'),
            Tab(icon: Icon(Icons.style), text: 'Styles'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildColorMatchingTab(),
          _buildPaletteTab(),
          _buildProblemsTab(),
          _buildStylesTab(),
        ],
      ),
    );
  }

  Widget _buildColorMatchingTab() {
    return _buildTabContent(
      title: 'Color Matching Suggestions',
      description: 'Enter a base color to get perfect matching suggestions',
      child: Column(
        children: [
          TextField(
            controller: _colorController,
            decoration: const InputDecoration(
              labelText: 'Base Color',
              hintText: 'e.g., Navy Blue, Burgundy, Emerald Green',
              prefixIcon: Icon(Icons.palette),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _isLoading ? null : _getColorMatching,
            icon: const Icon(Icons.search),
            label: const Text('Get Matching Colors'),
          ),
        ],
      ),
    );
  }

  Widget _buildPaletteTab() {
    return _buildTabContent(
      title: 'Color Palette Genius',
      description: 'Generate a complete color palette for any occasion',
      child: Column(
        children: [
          TextField(
            controller: _occasionController,
            decoration: const InputDecoration(
              labelText: 'Occasion',
              hintText: 'e.g., Wedding, Corporate Event, Casual Party',
              prefixIcon: Icon(Icons.event),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _seasonController,
            decoration: const InputDecoration(
              labelText: 'Season',
              hintText: 'e.g., Summer, Winter, Spring, Fall',
              prefixIcon: Icon(Icons.wb_sunny),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _isLoading ? null : _generatePalette,
            icon: const Icon(Icons.auto_awesome),
            label: const Text('Generate Palette'),
          ),
        ],
      ),
    );
  }

  Widget _buildProblemsTab() {
    return _buildTabContent(
      title: 'Solve Tailoring Problems',
      description: 'Get expert solutions to your tailoring challenges',
      child: Column(
        children: [
          TextField(
            controller: _problemController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Describe the Problem',
              hintText:
                  'e.g., Fabric puckering at seams, Uneven hem, Zipper won\'t stay up',
              prefixIcon: Icon(Icons.help_outline),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _isLoading ? null : _solveProblem,
            icon: const Icon(Icons.lightbulb),
            label: const Text('Get Solution'),
          ),
        ],
      ),
    );
  }

  Widget _buildStylesTab() {
    return _buildTabContent(
      title: 'Explain Complex Styles',
      description: 'Understand any fashion style in simple terms',
      child: Column(
        children: [
          TextField(
            controller: _styleController,
            decoration: const InputDecoration(
              labelText: 'Style Name',
              hintText: 'e.g., Bohemian, Minimalist, Vintage, Streetwear',
              prefixIcon: Icon(Icons.style),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _isLoading ? null : _explainStyle,
            icon: const Icon(Icons.info),
            label: const Text('Explain Style'),
          ),
        ],
      ),
    );
  }

  Widget _buildTabContent({
    required String title,
    required String description,
    required Widget child,
  }) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            color: AppColors.primary.withValues(alpha: 0.1),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          child,
          const SizedBox(height: 24),
          if (_isLoading)
            const Center(
              child: Column(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('AI is thinking...'),
                ],
              ),
            ),
          if (_result != null) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'AI Suggestion',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.copy),
                          onPressed: _copyToClipboard,
                          tooltip: 'Copy to clipboard',
                        ),
                      ],
                    ),
                    const Divider(),
                    const SizedBox(height: 8),
                    Text(
                      _result!,
                      style: const TextStyle(fontSize: 15, height: 1.5),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
