import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tailor_assistant/core/services/ai_fashion_service.dart';
import 'package:tailor_assistant/core/theme/app_colors.dart';

class AIFunnyCritiqueScreen extends StatefulWidget {
  const AIFunnyCritiqueScreen({super.key});

  @override
  State<AIFunnyCritiqueScreen> createState() => _AIFunnyCritiqueScreenState();
}

class _AIFunnyCritiqueScreenState extends State<AIFunnyCritiqueScreen> {
  final AIFashionService _aiService = AIFashionService();
  final _jobDescriptionController = TextEditingController();

  Map<String, String>? _critique;
  bool _isLoading = false;

  @override
  void dispose() {
    _jobDescriptionController.dispose();
    super.dispose();
  }

  Future<void> _generateCritique() async {
    if (_jobDescriptionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please describe the completed job'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _critique = null;
    });

    try {
      final result = await _aiService.generateFunnyCritique(
        _jobDescriptionController.text,
      );
      setState(() => _critique = result);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Failed to generate critique. Check your API key in settings.',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _copyToClipboard() {
    if (_critique != null) {
      final text =
          '''
Rating: ${_critique!['rating']}

${_critique!['comment1']}
${_critique!['comment2']}
${_critique!['comment3']}

${_critique!['closing']}
''';
      Clipboard.setData(ClipboardData(text: text));
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Copied to clipboard!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Funny Critique'),
        actions: [
          if (_critique != null)
            IconButton(
              icon: const Icon(Icons.copy),
              onPressed: _copyToClipboard,
              tooltip: 'Copy critique',
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Info Card
            Card(
              color: Colors.purple.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      Icons.emoji_emotions,
                      color: Colors.purple.shade700,
                      size: 32,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Get a Hilarious Review!',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.purple.shade700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Upload your completed job and let AI roast it with humor and wit!',
                            style: TextStyle(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Input Section
            const Text(
              'Describe Your Completed Job',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _jobDescriptionController,
              maxLines: 5,
              decoration: InputDecoration(
                hintText:
                    'e.g., Made a stunning red evening gown with gold embroidery for a wedding. The client loved the fitted bodice and flowing skirt.',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.description),
              ),
            ),
            const SizedBox(height: 16),

            // Generate Button
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _generateCritique,
              icon: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.auto_awesome),
              label: Text(_isLoading ? 'Generating...' : 'Get Funny Critique'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
                textStyle: const TextStyle(fontSize: 16),
              ),
            ),

            const SizedBox(height: 32),

            // Results Section
            if (_critique != null) ...[
              // Rating Card
              Card(
                elevation: 4,
                color: AppColors.primary,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const Icon(Icons.star, size: 48, color: Colors.white),
                      const SizedBox(height: 12),
                      const Text(
                        'AI Rating',
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _critique!['rating'] ?? '10/10',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Comments Section
              const Text(
                'Hilarious Comments',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              if (_critique!['comment1']?.isNotEmpty ?? false)
                _buildCommentCard(
                  _critique!['comment1']!,
                  Icons.sentiment_very_satisfied,
                  Colors.blue,
                ),

              if (_critique!['comment2']?.isNotEmpty ?? false)
                _buildCommentCard(
                  _critique!['comment2']!,
                  Icons.thumb_up,
                  Colors.green,
                ),

              if (_critique!['comment3']?.isNotEmpty ?? false)
                _buildCommentCard(
                  _critique!['comment3']!,
                  Icons.celebration,
                  Colors.orange,
                ),

              const SizedBox(height: 16),

              // Closing Remark
              if (_critique!['closing']?.isNotEmpty ?? false)
                Card(
                  color: Colors.purple.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          Icons.emoji_events,
                          color: Colors.purple.shade700,
                          size: 32,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _critique!['closing']!,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.purple.shade900,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCommentCard(String comment, IconData icon, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.2),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                comment,
                style: const TextStyle(fontSize: 15, height: 1.4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
