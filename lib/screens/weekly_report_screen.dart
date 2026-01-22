// ignore_for_file: depend_on_referenced_packages

import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart' as printing;

class PdfReportService {
  PdfReportService._();
  static final PdfReportService instance = PdfReportService._();

  /// TODO: replace this stub with real PDF generation logic from your service.
  Future<Uint8List> generateWeeklyReport(String userId) async {
    // Return an empty byte array as a placeholder PDF.
    return Uint8List.fromList([]);
  }
}

class WeeklyReportScreen extends StatefulWidget {
  const WeeklyReportScreen({Key? key}) : super(key: key);

  @override
  State<WeeklyReportScreen> createState() => _WeeklyReportScreenState();
}

class _WeeklyReportScreenState extends State<WeeklyReportScreen> {
  late Future<Uint8List> _futurePdf;

  @override
  void initState() {
    super.initState();
    // TODO: replace 'demoUser' with real user id.
    _futurePdf = PdfReportService.instance.generateWeeklyReport('demoUser');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Weekly Study Report')),
      body: FutureBuilder<Uint8List>(
        future: _futurePdf,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData) {
            return const Center(child: Text('Failed to generate report.'));
          }
          final bytes = snapshot.data!;
          return printing.PdfPreview(
            build: (format) async => bytes,
            allowPrinting: true,
            allowSharing: true,
            pdfFileName: 'weekly_report.pdf',
          );
        },
      ),
    );
  }
}
