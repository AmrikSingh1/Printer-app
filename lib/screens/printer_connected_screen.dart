import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:printing/printing.dart';
import 'package:pdf/widgets.dart' as pw;

import 'print_success_screen.dart';

class PrinterConnectedScreen extends StatelessWidget {
  const PrinterConnectedScreen({
    super.key,
    required this.printerName,
    required this.filePath,
    required this.fileName,
    this.printer,
  });

  final String printerName;
  final String filePath;
  final String fileName;
  final Printer? printer;

  Future<void> _printDocument(BuildContext context) async {
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: Color(0xFF5874FF)),
            const SizedBox(height: 16),
            Text(
              'Printing document...',
              style: GoogleFonts.barlow(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );

    try {
      // Create PDF from file
      final pdf = pw.Document();

      // For images, add them to PDF
      if (filePath.toLowerCase().endsWith('.jpg') ||
          filePath.toLowerCase().endsWith('.jpeg') ||
          filePath.toLowerCase().endsWith('.png')) {
        final imageBytes = await File(filePath).readAsBytes();
        final image = pw.MemoryImage(imageBytes);

        pdf.addPage(
          pw.Page(build: (context) => pw.Center(child: pw.Image(image))),
        );
      } else {
        // For PDFs and other documents, create a simple page
        pdf.addPage(
          pw.Page(
            build: (context) => pw.Center(
              child: pw.Text(
                'Document: $fileName',
                style: const pw.TextStyle(fontSize: 24),
              ),
            ),
          ),
        );
      }

      // Print the document using the selected printer or system dialog
      // Use directPrintPdf only if a specific printer URL is available (not system default)
      if (printer != null && printer!.url != 'system_print_service') {
        await Printing.directPrintPdf(
          printer: printer!,
          onLayout: (format) => pdf.save(),
        );
      } else {
        // Fallback to system dialog (layoutPdf) for generic "system" printer or null
        await Printing.layoutPdf(onLayout: (format) => pdf.save());
      }

      // Simulate printing delay
      await Future.delayed(const Duration(seconds: 2));

      if (context.mounted) {
        Navigator.pop(context); // Close loading dialog
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const PrintSuccessScreen()),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to print: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEDEDED),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    'Printer Status',
                    style: GoogleFonts.barlow(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Icon(Icons.check_circle, size: 120, color: Colors.green[400]),
            const SizedBox(height: 32),
            Text(
              'Printer Connected',
              style: GoogleFonts.barlow(
                fontSize: 28,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.print,
                        size: 48,
                        color: Color(0xFF5874FF),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              printerName,
                              style: GoogleFonts.barlow(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Ready to print',
                              style: GoogleFonts.barlow(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 20),
                  _InfoRow(label: 'Document', value: fileName),
                  const SizedBox(height: 12),
                  _InfoRow(
                    label: 'Status',
                    value: 'Connected',
                    valueColor: Colors.green[600],
                  ),
                ],
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: GestureDetector(
                onTap: () => _printDocument(context),
                child: Container(
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF5874FF), Color(0xFF93A3F5)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF7086F3)),
                  ),
                  child: Center(
                    child: Text(
                      'Continue to Print',
                      style: GoogleFonts.barlow(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.barlow(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey[600],
          ),
        ),
        Text(
          value,
          style: GoogleFonts.barlow(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: valueColor ?? Colors.black,
          ),
        ),
      ],
    );
  }
}
