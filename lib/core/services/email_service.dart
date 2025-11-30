import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EmailService {
  // TODO: Get config from settings
  final String username = 'user@example.com';
  final String password = 'password';
  final String host = 'smtp.gmail.com';
  final int port = 587;

  Future<void> sendReceiptEmail(String recipientEmail, File receiptFile) async {
    // Note: This is a placeholder. Real SMTP requires valid credentials.
    // In a real app, we would read these from Hive settings.
    
    // final smtpServer = gmail(username, password);
    // Use a dummy server for now or just log it
    print('Sending email to $recipientEmail with attachment ${receiptFile.path}');
    
    /*
    final message = Message()
      ..from = Address(username, 'Tailor Assistant')
      ..recipients.add(recipientEmail)
      ..subject = 'Your Receipt from Tailor Assistant'
      ..text = 'Please find attached your receipt.'
      ..attachments.add(FileAttachment(receiptFile));

    try {
      final sendReport = await send(message, smtpServer);
      print('Message sent: ' + sendReport.toString());
    } on MailerException catch (e) {
      print('Message not sent. \n' + e.toString());
    }
    */
  }
}

final emailServiceProvider = Provider((ref) => EmailService());
