// simple PdfReportService stub that returns an empty PDF
import 'dart:typed_data';
import 'package:pdf/widgets.dart' as pw;

class PdfReportService {
  PdfReportService._private();
  static final PdfReportService instance = PdfReportService._private();

  /// Generate a basic weekly report as PDF bytes
  Future<Uint8List> generateWeeklyReport(String userId) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        build: (context) => pw.Center(
          child: pw.Column(
            mainAxisAlignment: pw.MainAxisAlignment.center,
            children: [
              pw.Text('Weekly Study Report', style: pw.TextStyle(fontSize: 28)),
              pw.SizedBox(height: 12),
              pw.Text('User: $userId'),
              pw.Text('This is sample PDF generated locally.'),
            ],
          ),
        ),
      ),
    );
    return pdf.save();
  }
}
