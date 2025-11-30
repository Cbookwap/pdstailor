import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tailor_assistant/core/services/firebase_service.dart';

class FcmTokenScreen extends StatelessWidget {
  const FcmTokenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fcmToken = FirebaseService().fcmToken;

    return Scaffold(
      appBar: AppBar(title: const Text('FCM Token')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Your FCM Token:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey),
              ),
              child: SelectableText(
                fcmToken ?? 'Token not available yet...',
                style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: fcmToken != null
                  ? () {
                      Clipboard.setData(ClipboardData(text: fcmToken));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('✅ Token copied to clipboard!'),
                        ),
                      );
                    }
                  : null,
              icon: const Icon(Icons.copy),
              label: const Text('Copy Token'),
            ),
            const SizedBox(height: 32),
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'How to Test:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text('1. Copy the token above'),
                    Text('2. Go to Firebase Console'),
                    Text('3. Navigate to Messaging'),
                    Text('4. Click "Send test message"'),
                    Text('5. Paste your token'),
                    Text('6. Send!'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
