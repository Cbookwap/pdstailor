import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:tailor_assistant/features/jobs/domain/entities/job.dart';
import 'package:tailor_assistant/features/customer/domain/entities/customer.dart';
import 'package:tailor_assistant/core/domain/app_settings.dart';
import 'package:universal_html/html.dart' as html;

class PdfService {
  Future<void> generateReceipt(Job job) async {
    final pdf = pw.Document();

    // Load Settings
    final settingsBox = await Hive.openBox('settings');
    final settings = AppSettings(
      shopName: settingsBox.get('shopName', defaultValue: 'Peculiar Couture'),
      shopAddress: settingsBox.get('shopAddress'),
      phoneContact: settingsBox.get('phoneContact'),
      shopLogo: settingsBox.get('shopLogo'),
      bankName: settingsBox.get('bankName'),
      bankAccountNumber: settingsBox.get('bankAccountNumber'),
      accountName: settingsBox.get('accountName'),
      instagramHandle: settingsBox.get('instagram'),
      facebookPage: settingsBox.get('facebook'),
      whatsappBusiness: settingsBox.get('whatsappBusiness'),
    );

    // Load Customer
    final customerBox = await Hive.openBox<Customer>('customers');
    final customer = customerBox.get(job.customerId);

    // Load Logo Image
    pw.MemoryImage? logoImage;
    if (settings.shopLogo != null) {
      if (kIsWeb) {
        // On web, we can't read File path directly if it's a local path from image_picker
        // But for now, let's skip logo on web if it's a file path, or try to load if it's an asset
        // Realistically on web, image_picker gives a blob URL or we need to upload it.
        // For this demo, we might skip logo on web if it's complex.
      } else if (File(settings.shopLogo!).existsSync()) {
        final imageBytes = await File(settings.shopLogo!).readAsBytes();
        logoImage = pw.MemoryImage(imageBytes);
      }
    }

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header Section
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      if (logoImage != null)
                        pw.Container(
                          width: 80,
                          height: 80,
                          margin: const pw.EdgeInsets.only(bottom: 10),
                          child: pw.Image(logoImage),
                        ),
                      pw.Text(
                        settings.shopName,
                        style: pw.TextStyle(
                          fontSize: 24,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.blue900,
                        ),
                      ),
                      if (settings.shopAddress != null &&
                          settings.shopAddress!.isNotEmpty)
                        pw.Text(
                          settings.shopAddress!,
                          style: const pw.TextStyle(fontSize: 10),
                        ),
                      if (settings.phoneContact != null &&
                          settings.phoneContact!.isNotEmpty)
                        pw.Text(
                          'Tel: ${settings.phoneContact}',
                          style: const pw.TextStyle(fontSize: 10),
                        ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'INVOICE',
                        style: pw.TextStyle(
                          fontSize: 30,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.grey300,
                        ),
                      ),
                      pw.SizedBox(height: 10),
                      pw.Text(
                        'Invoice #: ${job.id.substring(0, 8).toUpperCase()}',
                      ),
                      pw.Text(
                        'Date: ${DateTime.now().toString().split(' ')[0]}',
                      ),
                      pw.Text(
                        'Due Date: ${job.deliveryDate.toString().split(' ')[0]}',
                      ),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 30),

              // Bill To Section
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey100,
                  borderRadius: pw.BorderRadius.circular(4),
                ),
                child: pw.Row(
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'Bill To:',
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                        ),
                        pw.SizedBox(height: 5),
                        pw.Text(
                          customer?.name ?? 'Guest Customer',
                          style: pw.TextStyle(
                            fontSize: 14,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        if (customer?.phone != null) pw.Text(customer!.phone),
                      ],
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 30),

              // Job Details Table
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey300),
                children: [
                  // Table Header
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColors.blue50),
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(
                          'Description',
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(
                          'Fabric Type',
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(
                          'Amount',
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                          textAlign: pw.TextAlign.right,
                        ),
                      ),
                    ],
                  ),
                  // Table Row
                  pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(job.description),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(job.fabricType),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(
                          _formatCurrency(job.price),
                          textAlign: pw.TextAlign.right,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 20),

              // Totals
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Container(
                    width: 200,
                    child: pw.Column(
                      children: [
                        _buildTotalRow('Subtotal', _formatCurrency(job.price)),
                        _buildTotalRow(
                          'Deposit Paid',
                          _formatCurrency(job.deposit),
                          color: PdfColors.green700,
                        ),
                        pw.Divider(),
                        _buildTotalRow(
                          'Balance Due',
                          _formatCurrency(job.balance),
                          isBold: true,
                          color: PdfColors.red700,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 40),

              // Payment Info
              if (settings.bankName != null &&
                  settings.bankAccountNumber != null)
                pw.Container(
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey300),
                    borderRadius: pw.BorderRadius.circular(4),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Payment Information',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                      pw.SizedBox(height: 5),
                      pw.Text('Bank: ${settings.bankName}'),
                      pw.Text('Account Number: ${settings.bankAccountNumber}'),
                      if (settings.accountName != null)
                        pw.Text('Account Name: ${settings.accountName}'),
                    ],
                  ),
                ),

              pw.Spacer(),

              // Footer
              pw.Divider(),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Thank you for your business!',
                    style: pw.TextStyle(fontStyle: pw.FontStyle.italic),
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      if (settings.instagramHandle != null)
                        pw.Text(
                          'IG: ${settings.instagramHandle}',
                          style: const pw.TextStyle(fontSize: 9),
                        ),
                      if (settings.whatsappBusiness != null)
                        pw.Text(
                          'WhatsApp: ${settings.whatsappBusiness}',
                          style: const pw.TextStyle(fontSize: 9),
                        ),
                    ],
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );

    final bytes = await pdf.save();

    if (kIsWeb) {
      // Web Download
      final blob = html.Blob([bytes], 'application/pdf');
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement()
        ..href = url
        ..style.display = 'none'
        ..download = 'invoice_${job.id.substring(0, 8)}.pdf';
      html.document.body?.children.add(anchor);
      anchor.click();
      html.document.body?.children.remove(anchor);
      html.Url.revokeObjectUrl(url);
    } else {
      // Mobile/Desktop Save
      final output = await getTemporaryDirectory();
      final file = File('${output.path}/invoice_${job.id.substring(0, 8)}.pdf');
      await file.writeAsBytes(bytes);
      // Return file path or open it?
      // For now we just save it. The UI can show a snackbar.
    }
  }

  pw.Widget _buildTotalRow(
    String label,
    String value, {
    bool isBold = false,
    PdfColor? color,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  String _formatCurrency(double amount) {
    return 'N${amount.toStringAsFixed(2)}';
  }
}

final pdfServiceProvider = Provider((ref) => PdfService());
