import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vaibhav_geometer_app/src/model/cbt/cbt_models.dart';

/// Manages PDF downloading/caching for offline study, external opening, sharing,
/// and native custom mock-test PDF generation.
class PdfService {
  PdfService._();

  static Future<Directory> _cacheDir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/cached_pdfs');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  static String _safeName(String filename) => filename.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');

  static Future<File?> getCachedFile(String filename) async {
    final dir = await _cacheDir();
    final f = File('${dir.path}/${_safeName(filename)}');
    return await f.exists() && await f.length() > 0 ? f : null;
  }

  static Future<File> savePdfBytes(String filename, List<int> bytes) async {
    final dir = await _cacheDir();
    final file = File('${dir.path}/${_safeName(filename)}');
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsBytes(bytes, flush: true);
    await tmp.rename(file.path);
    return file;
  }

  static Future<File> downloadPdf({required String url, required String filename}) async {
    final dir = await _cacheDir();
    final file = File('${dir.path}/${_safeName(filename)}');
    if (await file.exists() && await file.length() > 0) return file;

    final resp = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 45));
    if (resp.statusCode != 200 || resp.bodyBytes.isEmpty) {
      throw Exception('Download failed (HTTP ${resp.statusCode})');
    }
    return savePdfBytes(filename, resp.bodyBytes);
  }

  static Future<void> openRemoteOrCached({
    required String url,
    required String filename,
    BuildContext? context,
    String? title,
    bool forceBrowser = false,
  }) async {
    if (forceBrowser) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      return;
    }

    final label = title ?? filename;
    final messenger = context != null && context.mounted ? ScaffoldMessenger.of(context) : null;

    var file = await getCachedFile(filename);
    if (file == null) {
      messenger?.hideCurrentSnackBar();
      messenger?.showSnackBar(
        SnackBar(
          content: Text('Downloading $label…'),
          duration: const Duration(seconds: 30),
        ),
      );
      try {
        file = await downloadPdf(url: url, filename: filename);
        messenger?.hideCurrentSnackBar();
      } catch (e) {
        messenger?.hideCurrentSnackBar();
        messenger?.showSnackBar(
          SnackBar(
            content: Text('Could not open $label: $e'),
            action: SnackBarAction(
              label: 'Browser',
              onPressed: () {
                launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
              },
            ),
          ),
        );
        return;
      }
    }

    final result = await OpenFilex.open(file.path);
    if (result.type != ResultType.done) {
      messenger?.hideCurrentSnackBar();
      messenger?.showSnackBar(
        SnackBar(
          content: Text('No PDF app found to open $label (${result.message})'),
          action: SnackBarAction(
            label: 'Share',
            onPressed: () => shareFile(file!, subject: label),
          ),
        ),
      );
    }
  }

  static Future<void> shareFile(File file, {String? subject}) async {
    await SharePlus.instance.share(ShareParams(files: [XFile(file.path)], subject: subject));
  }

  static Future<int> cachedStorageBytes() async {
    final dir = await _cacheDir();
    var total = 0;
    await for (final entity in dir.list(recursive: true)) {
      if (entity is File) total += await entity.length();
    }
    return total;
  }

  static Future<void> clearCache() async {
    final dir = await _cacheDir();
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  }

  /// Generates a clean custom mixed mock test PDF summary + answer key natively on device.
  static Future<File> generateCustomMockPdf({
    required String title,
    required String subtitle,
    required List<ExamQuestion> questions,
  }) async {
    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              color: PdfColor.fromHex('#0F172A'),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  title,
                  style: pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  subtitle,
                  style: pw.TextStyle(color: PdfColor.fromHex('#38BDF8'), fontSize: 11),
                ),
                pw.SizedBox(height: 6),
                pw.Text(
                  'Total Questions: ${questions.length}  •  Generated by Vaibhav Geometer Android App',
                  style: const pw.TextStyle(color: PdfColors.grey300, fontSize: 9.5),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 16),
          pw.Text(
            'Question Sheet Index',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.TableHelper.fromTextArray(
            headerDecoration: pw.BoxDecoration(color: PdfColor.fromHex('#E2E8F0')),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9.5),
            cellStyle: const pw.TextStyle(fontSize: 9),
            headers: ['#', 'Question ID', 'Type', 'Marks', 'Topic / Course', 'Image Reference'],
            data: List.generate(questions.length, (i) {
              final q = questions[i];
              return [
                '${i + 1}',
                q.id,
                q.type,
                '+${q.marks}${q.negativeMarks > 0 ? ' / -${q.negativeMarks}' : ''}',
                q.subTopic.isNotEmpty
                    ? q.subTopic
                    : (q.courseCode.isNotEmpty ? q.courseCode : q.topic),
                q.year,
              ];
            }),
          ),
          pw.SizedBox(height: 18),
          pw.Text(
            'Official Answer Key Matrix',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.TableHelper.fromTextArray(
            headerDecoration: pw.BoxDecoration(color: PdfColor.fromHex('#DCFCE7')),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9.5),
            cellStyle: const pw.TextStyle(fontSize: 9),
            headers: ['#', 'ID', 'Type', 'Official Answer Key'],
            data: List.generate(questions.length, (i) {
              final q = questions[i];
              return ['${i + 1}', q.id, q.type, q.answerKey];
            }),
          ),
        ],
      ),
    );

    final dir = await _cacheDir();
    final safeTitle = _safeName(title.toLowerCase().replaceAll(' ', '_'));
    final file = File('${dir.path}/${safeTitle}_${DateTime.now().millisecondsSinceEpoch}.pdf');
    await file.writeAsBytes(await doc.save(), flush: true);
    return file;
  }
}
