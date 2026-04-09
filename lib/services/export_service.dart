import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:intl/intl.dart';
import '../models/idea_model.dart';

class ExportService {
  Future<String?> exportIdeasToPdf(List<Idea> ideas) async {
    try {
      // 1. Request Permission
      if (!kIsWeb && Platform.isAndroid) {
        // For Android 13+ (SDK 33+), storage permission is split
        // For writing to public Downloads, we often need manageExternalStorage or specific MediaStore logic
        // But for simplicity and common usage:
        if (await Permission.manageExternalStorage.request().isGranted ||
            await Permission.storage.request().isGranted) {
          // Permission granted
        } else {
          return 'Permission denied. Please grant storage access.';
        }
      }

      // 2. Create PDF
      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          header: (pw.Context context) => pw.Container(
            alignment: pw.Alignment.centerRight,
            margin: const pw.EdgeInsets.only(bottom: 3.0 * PdfPageFormat.mm),
            padding: const pw.EdgeInsets.only(bottom: 3.0 * PdfPageFormat.mm),
            decoration: const pw.BoxDecoration(
              border: pw.Border(
                bottom: pw.BorderSide(width: 0.5, color: PdfColors.grey),
              ),
            ),
            child: pw.Text(
              'Content Planner+ - Ideas Export',
              style: pw.TextStyle(color: PdfColors.grey, fontSize: 10),
            ),
          ),
          footer: (pw.Context context) => pw.Container(
            alignment: pw.Alignment.centerRight,
            margin: const pw.EdgeInsets.only(top: 1.0 * PdfPageFormat.cm),
            child: pw.Text(
              'Page ${context.pageNumber} of ${context.pagesCount}',
              style: pw.TextStyle(color: PdfColors.grey, fontSize: 10),
            ),
          ),
          build: (pw.Context context) {
            return [
              pw.Text(
                'My Creative Ideas',
                style: pw.TextStyle(
                  fontSize: 28,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.blue900,
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Text(
                'Exported on: ${DateFormat('MMMM dd, yyyy HH:mm').format(DateTime.now())}',
                style: pw.TextStyle(fontSize: 12, color: PdfColors.grey700),
              ),
              pw.SizedBox(height: 30),
              ...ideas.map(
                (idea) => pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Expanded(
                          child: pw.Text(
                            idea.title.isNotEmpty
                                ? idea.title
                                : 'Untitled Idea',
                            style: pw.TextStyle(
                              fontSize: 18,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                        ),
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: pw.BoxDecoration(
                            color: PdfColors.grey200,
                            borderRadius: const pw.BorderRadius.all(
                              pw.Radius.circular(4),
                            ),
                          ),
                          child: pw.Text(
                            idea.status.name.toUpperCase(),
                            style: const pw.TextStyle(fontSize: 10),
                          ),
                        ),
                      ],
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Platform: ${idea.platform ?? 'N/A'} | Type: ${idea.contentType ?? 'N/A'}',
                      style: pw.TextStyle(
                        fontSize: 10,
                        color: PdfColors.grey600,
                      ),
                    ),
                    pw.SizedBox(height: 10),
                    pw.Text(idea.text, style: const pw.TextStyle(fontSize: 12)),
                    if (idea.tags.isNotEmpty) ...[
                      pw.SizedBox(height: 6),
                      pw.Text(
                        'Tags: ${idea.tags.join(', ')}',
                        style: pw.TextStyle(
                          color: PdfColors.blue700,
                          fontSize: 10,
                          fontStyle: pw.FontStyle.italic,
                        ),
                      ),
                    ],
                    pw.Padding(
                      padding: const pw.EdgeInsets.symmetric(vertical: 15),
                      child: pw.Divider(
                        color: PdfColors.grey300,
                        thickness: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ];
          },
        ),
      );

      // 3. Define File Path
      String? directoryPath;
      if (Platform.isAndroid) {
        // Standard public Downloads folder
        directoryPath = '/storage/emulated/0/Download';
        final dir = Directory(directoryPath);
        if (!await dir.exists()) {
          // Alternative path or fallback
          final externalDir = await getExternalStorageDirectory();
          directoryPath = externalDir?.path;
        }
      } else if (Platform.isIOS) {
        final dir = await getApplicationDocumentsDirectory();
        directoryPath = dir.path;
      } else {
        final dir = await getDownloadsDirectory();
        directoryPath = dir?.path;
      }

      if (directoryPath == null) {
        return 'Could not locate a folder to save the PDF.';
      }

      final fileName =
          'ContentPlanner+_Export_${DateFormat('yyyyMMdd_HHmm').format(DateTime.now())}.pdf';
      final file = File('$directoryPath/$fileName');

      // 4. Save File
      await file.writeAsBytes(await pdf.save());

      return 'PDF exported successfully to:\n$directoryPath/$fileName';
    } catch (e) {
      return 'Error: $e';
    }
  }
}
