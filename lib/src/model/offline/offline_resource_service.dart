import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:vaibhav_geometer_app/src/constants.dart';
import 'package:vaibhav_geometer_app/src/model/jam/jam_models.dart';
import 'package:vaibhav_geometer_app/src/model/jam/jam_providers.dart';
import 'package:vaibhav_geometer_app/src/model/pdf/pdf_service.dart';
import 'package:vaibhav_geometer_app/src/model/unpg/unpg_models.dart';
import 'package:vaibhav_geometer_app/src/model/unpg/unpg_providers.dart';

enum OfflineCategory {
  jamScreenshots('JAM PYQ Screenshots', 'All official question scans (885+)'),
  unpgScreenshots('UNPG Screenshots', 'Sem V question scans when available'),
  jamPdfs('JAM PDFs & Keys', 'Syllabus, 22-yr archive, answer keys & mock PDFs'),
  unpgPdfs('UNPG PDFs & Syllabi', 'Sem VI syllabi & Sem V exam paper PDFs'),
  cuetPdfs('CUET-PG PDFs', 'Mathematics SCQP19 papers (2024–2026)');

  const OfflineCategory(this.label, this.description);
  final String label;
  final String description;
}

class OfflineResourceItem {
  const OfflineResourceItem({
    required this.url,
    required this.isImage,
    required this.category,
    this.filename,
  });

  final String url;
  final bool isImage;
  final OfflineCategory category;
  final String? filename; // Required when isImage == false
}

class OfflineCategoryStats {
  const OfflineCategoryStats({
    this.total = 0,
    this.downloaded = 0,
    this.bytes = 0,
  });

  final int total;
  final int downloaded;
  final int bytes;

  bool get isComplete => total > 0 && downloaded >= total;
}

class OfflineDownloadState {
  const OfflineDownloadState({
    this.stats = const {},
    this.isLoadingStats = false,
    this.activeCategory,
    this.downloadingAll = false,
    this.completed = 0,
    this.total = 0,
    this.failed = 0,
    this.skipped = 0,
    this.lastMessage = '',
  });

  final Map<OfflineCategory, OfflineCategoryStats> stats;
  final bool isLoadingStats;
  final OfflineCategory? activeCategory;
  final bool downloadingAll;
  final int completed;
  final int total;
  final int failed;
  final int skipped;
  final String lastMessage;

  bool get isDownloading => activeCategory != null || downloadingAll;
  double get progress => total <= 0 ? 0 : (completed / total).clamp(0.0, 1.0);
  int get totalStorageBytes => stats.values.fold(0, (acc, s) => acc + s.bytes);

  OfflineDownloadState copyWith({
    Map<OfflineCategory, OfflineCategoryStats>? stats,
    bool? isLoadingStats,
    OfflineCategory? activeCategory,
    bool clearActiveCategory = false,
    bool? downloadingAll,
    int? completed,
    int? total,
    int? failed,
    int? skipped,
    String? lastMessage,
  }) {
    return OfflineDownloadState(
      stats: stats ?? this.stats,
      isLoadingStats: isLoadingStats ?? this.isLoadingStats,
      activeCategory: clearActiveCategory ? null : (activeCategory ?? this.activeCategory),
      downloadingAll: downloadingAll ?? this.downloadingAll,
      completed: completed ?? this.completed,
      total: total ?? this.total,
      failed: failed ?? this.failed,
      skipped: skipped ?? this.skipped,
      lastMessage: lastMessage ?? this.lastMessage,
    );
  }
}

/// Manages permanent on-device offline storage for remote question screenshots
/// (separate from OS-evicted temp caches) and PDFs via [PdfService].
/// Keeping resources downloadable on demand ensures the APK stays well under 100 MB.
class OfflineResourceService {
  OfflineResourceService._();

  static String? _imagesDirPath;

  static Future<Directory> _imagesDir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/offline_images');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    _imagesDirPath = dir.path;
    return dir;
  }

  static String imageFilenameForUrl(String url) {
    final hash = sha256.convert(utf8.encode(url)).toString().substring(0, 28);
    final uri = Uri.tryParse(url);
    final path = uri?.path.toLowerCase() ?? '';
    String ext = '.png';
    if (path.endsWith('.jpg') || path.endsWith('.jpeg')) {
      ext = '.jpg';
    } else if (path.endsWith('.webp')) {
      ext = '.webp';
    }
    return '$hash$ext';
  }

  /// Fast synchronous lookup once [_imagesDir] has been initialized.
  static File? getLocalImageFileSync(String url) {
    if (url.isEmpty || _imagesDirPath == null) return null;
    final f = File('$_imagesDirPath/${imageFilenameForUrl(url)}');
    return f.existsSync() && f.lengthSync() > 0 ? f : null;
  }

  static Future<File?> getLocalImageFile(String url) async {
    if (url.isEmpty) return null;
    final dir = await _imagesDir();
    final f = File('${dir.path}/${imageFilenameForUrl(url)}');
    if (await f.exists() && await f.length() > 0) return f;
    return null;
  }

  static Future<void> saveImageBytes(String url, List<int> bytes) async {
    if (url.isEmpty || bytes.isEmpty) return;
    final dir = await _imagesDir();
    final target = File('${dir.path}/${imageFilenameForUrl(url)}');
    final tmp = File('${target.path}.tmp');
    await tmp.writeAsBytes(bytes, flush: true);
    await tmp.rename(target.path);
  }

  static Future<int> imageStorageBytes() async {
    final dir = await _imagesDir();
    var total = 0;
    await for (final entity in dir.list(recursive: true)) {
      if (entity is File && !entity.path.endsWith('.tmp')) {
        total += await entity.length();
      }
    }
    return total;
  }

  static Future<void> clearImages() async {
    final dir = await _imagesDir();
    if (await dir.exists()) {
      await dir.delete(recursive: true);
      await dir.create(recursive: true);
    }
  }

  static Future<void> clearAll() async {
    await clearImages();
    await PdfService.clearCache();
  }

  static List<OfflineResourceItem> collectItemsForCategory({
    required OfflineCategory category,
    required JamDataset? jam,
    required UnpgDataset? unpg,
  }) {
    final items = <OfflineResourceItem>[];
    final seen = <String>{};

    void addImage(String url) {
      if (url.isEmpty || !seen.add(url)) return;
      items.add(OfflineResourceItem(url: url, isImage: true, category: category));
    }

    void addPdf(String url, String filename) {
      if (url.isEmpty || filename.isEmpty || !seen.add(filename)) return;
      items.add(
        OfflineResourceItem(
          url: url,
          isImage: false,
          category: category,
          filename: filename,
        ),
      );
    }

    switch (category) {
      case OfflineCategory.jamScreenshots:
        if (jam != null) {
          for (final q in jam.allQuestionsById.values) {
            addImage(q.imageUrl);
          }
          for (final p in jam.pyqs) {
            final url =
                '${AppConstants.jamBaseUrl}/assets/PYQs_Screenshots/${p.year}/JAM_${p.year}_Q${p.questionNumber}.png';
            addImage(url);
          }
        }
      case OfflineCategory.unpgScreenshots:
        if (unpg != null) {
          for (final t in unpg.tests) {
            for (final q in t.questions) {
              addImage(q.imageUrl);
            }
          }
        }
      case OfflineCategory.jamPdfs:
        addPdf(AppConstants.jamSyllabusPdf, 'JAM_Syllabus.pdf');
        addPdf(AppConstants.jamOriginalPyqsPdf, 'MA2005-2026_Original_PYQs.pdf');
        addPdf(
          AppConstants.jamAnalyticsReportPdf,
          'IIT_JAM_MA_Project_Statistics_and_Analytics_Report.pdf',
        );
        for (final k in AppConstants.jamAnswerKeys) {
          final file = k['file']!;
          addPdf('${AppConstants.jamBaseUrl}/assets/PYQs_Answer%20Keys/$file', file);
        }
        if (jam != null) {
          for (final p in jam.pdfManifest) {
            addPdf(p.url, p.filename);
          }
        }
      case OfflineCategory.unpgPdfs:
        addPdf(AppConstants.unpgSyllabusPdf, '5th_Sem_Syllabus.pdf');
        addPdf(AppConstants.unpgSem6MathSyllabusPdf, 'Math_6th_Sem_Syllabus.pdf');
        addPdf(AppConstants.unpgSem6PhysicsSyllabusPdf, 'Physics_6th_Sem_Syllabus.pdf');
        if (unpg != null) {
          for (final p in unpg.pdfManifest) {
            addPdf(p.url, p.pdfFile);
          }
        }
      case OfflineCategory.cuetPdfs:
        for (final p in AppConstants.cuetPapers) {
          addPdf(p['url']!, 'CUET_PG_${p['year']}_Math.pdf');
        }
    }
    return items;
  }

  static String formatBytes(int b) {
    if (b < 1024) return '$b B';
    if (b < 1024 * 1024) return '${(b / 1024).toStringAsFixed(1)} KB';
    return '${(b / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}

final offlineDownloadProvider =
    NotifierProvider<OfflineDownloadNotifier, OfflineDownloadState>(
      OfflineDownloadNotifier.new,
    );

class OfflineDownloadNotifier extends Notifier<OfflineDownloadState> {
  bool _cancelRequested = false;

  @override
  OfflineDownloadState build() {
    Future.microtask(refreshStats);
    return const OfflineDownloadState();
  }

  void cancelDownload() {
    _cancelRequested = true;
    state = state.copyWith(lastMessage: 'Cancelling download...');
  }

  Future<void> refreshStats() async {
    state = state.copyWith(isLoadingStats: true);
    final jam = ref.read(jamDatasetProvider).value;
    final unpg = ref.read(unpgDatasetProvider).value;
    final nextStats = <OfflineCategory, OfflineCategoryStats>{};

    for (final cat in OfflineCategory.values) {
      final items = OfflineResourceService.collectItemsForCategory(
        category: cat,
        jam: jam,
        unpg: unpg,
      );
      var downloaded = 0;
      var bytes = 0;
      for (final item in items) {
        final File? f = item.isImage
            ? await OfflineResourceService.getLocalImageFile(item.url)
            : await PdfService.getCachedFile(item.filename!);
        if (f != null && await f.exists()) {
          final len = await f.length();
          if (len > 0) {
            downloaded++;
            bytes += len;
          }
        }
      }
      nextStats[cat] = OfflineCategoryStats(
        total: items.length,
        downloaded: downloaded,
        bytes: bytes,
      );
    }

    state = state.copyWith(stats: nextStats, isLoadingStats: false);
  }

  Future<void> downloadCategory(OfflineCategory category) async {
    if (state.isDownloading) return;
    _cancelRequested = false;

    final jam = await ref.read(jamDatasetProvider.future);
    final unpg = await ref.read(unpgDatasetProvider.future);
    final items = OfflineResourceService.collectItemsForCategory(
      category: category,
      jam: jam,
      unpg: unpg,
    );
    await _downloadItems(
      items,
      activeCategory: category,
      downloadingAll: false,
      label: category.label,
    );
  }

  Future<void> downloadAll() async {
    if (state.isDownloading) return;
    _cancelRequested = false;

    final jam = await ref.read(jamDatasetProvider.future);
    final unpg = await ref.read(unpgDatasetProvider.future);
    final items = <OfflineResourceItem>[];
    for (final cat in OfflineCategory.values) {
      items.addAll(
        OfflineResourceService.collectItemsForCategory(
          category: cat,
          jam: jam,
          unpg: unpg,
        ),
      );
    }
    await _downloadItems(
      items,
      activeCategory: null,
      downloadingAll: true,
      label: 'All Offline Resources',
    );
  }

  Future<void> _downloadItems(
    List<OfflineResourceItem> items, {
    required OfflineCategory? activeCategory,
    required bool downloadingAll,
    required String label,
  }) async {
    if (items.isEmpty) {
      state = state.copyWith(lastMessage: 'No downloadable items found for $label.');
      return;
    }

    state = state.copyWith(
      activeCategory: activeCategory,
      clearActiveCategory: activeCategory == null,
      downloadingAll: downloadingAll,
      completed: 0,
      total: items.length,
      failed: 0,
      skipped: 0,
      lastMessage: 'Starting $label...',
    );

    final client = http.Client();
    var completed = 0;
    var failed = 0;
    var skipped = 0;
    var nextIndex = 0;
    final workers = activeCategory == OfflineCategory.jamScreenshots ||
            activeCategory == OfflineCategory.unpgScreenshots
        ? 6
        : 4;

    Future<void> worker() async {
      while (!_cancelRequested) {
        final idx = nextIndex++;
        if (idx >= items.length) break;
        final item = items[idx];

        try {
          if (item.isImage) {
            final existing = await OfflineResourceService.getLocalImageFile(item.url);
            if (existing != null) {
              skipped++;
            } else {
              final resp = await client
                  .get(Uri.parse(item.url))
                  .timeout(const Duration(seconds: 25));
              if (resp.statusCode == 200 && resp.bodyBytes.isNotEmpty) {
                await OfflineResourceService.saveImageBytes(item.url, resp.bodyBytes);
              } else {
                failed++;
              }
            }
          } else {
            final existing = await PdfService.getCachedFile(item.filename!);
            if (existing != null && await existing.length() > 0) {
              skipped++;
            } else {
              final resp = await client
                  .get(Uri.parse(item.url))
                  .timeout(const Duration(seconds: 60));
              if (resp.statusCode == 200 && resp.bodyBytes.isNotEmpty) {
                await PdfService.savePdfBytes(item.filename!, resp.bodyBytes);
              } else {
                failed++;
              }
            }
          }
        } catch (_) {
          failed++;
        }

        completed++;
        if (completed % 3 == 0 || completed == items.length || _cancelRequested) {
          state = state.copyWith(
            completed: completed,
            failed: failed,
            skipped: skipped,
            lastMessage: 'Downloading $label: $completed / ${items.length}',
          );
        }
      }
    }

    try {
      await Future.wait(List.generate(workers, (_) => worker()));
    } finally {
      client.close();
    }

    final cancelled = _cancelRequested;
    final summary = cancelled
        ? 'Cancelled $label ($completed/${items.length} processed).'
        : 'Finished $label: ${completed - failed - skipped} new, $skipped cached'
            '${failed > 0 ? ', $failed unavailable' : ''}.';

    state = state.copyWith(
      clearActiveCategory: true,
      downloadingAll: false,
      completed: completed,
      failed: failed,
      skipped: skipped,
      lastMessage: summary,
    );
    await refreshStats();
  }

  Future<void> clearAll() async {
    if (state.isDownloading) return;
    await OfflineResourceService.clearAll();
    state = state.copyWith(lastMessage: 'Cleared all offline screenshots and PDFs.');
    await refreshStats();
  }

  Future<void> clearImagesOnly() async {
    if (state.isDownloading) return;
    await OfflineResourceService.clearImages();
    state = state.copyWith(lastMessage: 'Cleared offline screenshots.');
    await refreshStats();
  }

  Future<void> clearPdfsOnly() async {
    if (state.isDownloading) return;
    await PdfService.clearCache();
    state = state.copyWith(lastMessage: 'Cleared cached PDFs.');
    await refreshStats();
  }
}
