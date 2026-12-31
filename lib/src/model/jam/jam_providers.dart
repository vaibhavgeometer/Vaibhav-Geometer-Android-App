import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaibhav_geometer_app/src/constants.dart';
import 'package:vaibhav_geometer_app/src/model/cbt/cbt_models.dart';
import 'package:vaibhav_geometer_app/src/model/jam/jam_models.dart';
import 'package:vaibhav_geometer_app/src/model/settings/app_settings.dart';

final jamDatasetProvider = FutureProvider<JamDataset>((ref) async {
  final results = await Future.wait([
    rootBundle.loadString('assets/data/jam_tests.json'),
    rootBundle.loadString('assets/data/jam_pyqs_categorized.json'),
    rootBundle.loadString('assets/data/jam_pdf_manifest.json'),
  ]);

  final rawTests = jsonDecode(results[0]) as Map<String, dynamic>;
  final rawPyqs = jsonDecode(results[1]) as List<dynamic>;
  final rawPdfs = jsonDecode(results[2]) as List<dynamic>;

  final pyqs = rawPyqs.whereType<Map<String, dynamic>>().map(JamPyqMeta.fromJson).toList();
  final pyqById = {for (final p in pyqs) p.id: p};

  final tests = <MockTest>[];
  final allQuestionsById = <String, ExamQuestion>{};

  rawTests.forEach((id, value) {
    if (value is! Map<String, dynamic>) return;
    final rawQuestions = value['questions'];
    final questions = <ExamQuestion>[];
    if (rawQuestions is List) {
      for (final rq in rawQuestions) {
        if (rq is! Map<String, dynamic>) continue;
        final qId = (rq['id'] ?? '').toString();
        final meta = pyqById[qId];
        final q = ExamQuestion.fromJson(
          rq,
          portal: ExamPortal.jam,
          topic: meta?.topic ?? '',
          subTopic: meta?.subTopic ?? '',
        );
        questions.add(q);
        allQuestionsById[q.id] = q;
      }
    }

    tests.add(
      MockTest(
        id: id,
        portal: ExamPortal.jam,
        name: (value['name'] ?? id).toString(),
        category: (value['category'] ?? 'Other').toString(),
        pattern: (value['pattern'] ?? '').toString(),
        totalQuestions: (value['total_questions'] is num)
            ? (value['total_questions'] as num).toInt()
            : questions.length,
        totalMarks: (value['total_marks'] is num)
            ? (value['total_marks'] as num).toDouble()
            : questions.fold<double>(0, (s, q) => s + q.marks),
        durationMinutes: (value['duration_minutes'] is num)
            ? (value['duration_minutes'] as num).toInt()
            : 180,
        questions: questions,
        year: (value['year'] is num) ? (value['year'] as num).toInt() : null,
        era: (value['era'] ?? '').toString(),
        eraLabel: (value['era_label'] ?? '').toString(),
        mockPdfRelPath: (value['mock_pdf'] ?? value['paper_pdf'] ?? '').toString(),
      ),
    );
  });

  final pdfManifest = rawPdfs.whereType<Map<String, dynamic>>().map(JamPdfEntry.fromJson).toList();

  return JamDataset(
    tests: tests,
    pyqs: pyqs,
    pyqById: pyqById,
    pdfManifest: pdfManifest,
    allQuestionsById: allQuestionsById,
  );
});

class JamTrackerNotifier extends Notifier<JamTrackerState> {
  @override
  JamTrackerState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final rawTracker = prefs.getString(AppConstants.prefJamTracker);
    final rawScores = prefs.getString(AppConstants.prefJamScores);

    final questions = <String, JamQuestionTrackEntry>{};
    bool oos = false;
    String? lastUpdated;

    if (rawTracker != null && rawTracker.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawTracker) as Map<String, dynamic>;
        oos = decoded['oosMarkedUnnecessary'] == true;
        lastUpdated = decoded['lastUpdated']?.toString();
        final qMap = decoded['questions'];
        if (qMap is Map) {
          qMap.forEach((k, v) {
            if (v is Map<String, dynamic>) {
              questions[k.toString()] = JamQuestionTrackEntry.fromJson(v);
            } else if (v is Map) {
              questions[k.toString()] = JamQuestionTrackEntry.fromJson(
                v.map((a, b) => MapEntry(a.toString(), b)),
              );
            }
          });
        }
      } catch (_) {}
    }

    final scores = <String, String>{};
    if (rawScores != null && rawScores.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawScores) as Map<String, dynamic>;
        decoded.forEach((k, v) {
          scores[k] = v.toString();
        });
      } catch (_) {}
    }

    return JamTrackerState(
      questions: questions,
      scores: scores,
      oosMarkedUnnecessary: oos,
      lastUpdated: lastUpdated,
    );
  }

  Future<void> _persist() async {
    final prefs = ref.read(sharedPreferencesProvider);
    final trackerJson = {
      'questions': state.questions.map((k, v) => MapEntry(k, v.toJson())),
      'oosMarkedUnnecessary': state.oosMarkedUnnecessary,
      'lastUpdated': state.lastUpdated ?? DateTime.now().toIso8601String(),
    };
    await prefs.setString(AppConstants.prefJamTracker, jsonEncode(trackerJson));
    await prefs.setString(AppConstants.prefJamScores, jsonEncode(state.scores));
  }

  Future<void> toggleSolved(String qId) async {
    final existing = state.questions[qId] ?? const JamQuestionTrackEntry();
    final nextSolved = !existing.solved;
    final next = existing.copyWith(
      solved: nextSolved,
      solvedAt: nextSolved ? DateTime.now().toIso8601String() : null,
      clearSolvedAt: !nextSolved,
    );
    final updated = Map<String, JamQuestionTrackEntry>.from(state.questions)..[qId] = next;
    state = state.copyWith(questions: updated, lastUpdated: DateTime.now().toIso8601String());
    await _persist();
  }

  Future<void> setDifficulty(String qId, String? difficulty) async {
    final existing = state.questions[qId] ?? const JamQuestionTrackEntry();
    final next = existing.copyWith(
      difficulty: difficulty,
      clearDifficulty: difficulty == null || difficulty.isEmpty,
    );
    final updated = Map<String, JamQuestionTrackEntry>.from(state.questions)..[qId] = next;
    state = state.copyWith(questions: updated, lastUpdated: DateTime.now().toIso8601String());
    await _persist();
  }

  Future<void> setOosMarkedUnnecessary(bool value) async {
    state = state.copyWith(
      oosMarkedUnnecessary: value,
      lastUpdated: DateTime.now().toIso8601String(),
    );
    await _persist();
  }

  Future<void> recordScore(String testId, double earned, double maxMarks) async {
    final formatted = '${earned.toStringAsFixed(2)}/${maxMarks.toStringAsFixed(0)}';
    final updated = Map<String, String>.from(state.scores)..[testId] = formatted;
    state = state.copyWith(scores: updated, lastUpdated: DateTime.now().toIso8601String());
    await _persist();
  }

  Future<void> applyCloudState({
    required Map<String, JamQuestionTrackEntry> questions,
    required Map<String, String> scores,
    required bool oosMarkedUnnecessary,
    required String? lastUpdated,
  }) async {
    state = JamTrackerState(
      questions: questions,
      scores: scores,
      oosMarkedUnnecessary: oosMarkedUnnecessary,
      lastUpdated: lastUpdated ?? DateTime.now().toIso8601String(),
    );
    await _persist();
  }
}

final jamTrackerProvider = NotifierProvider<JamTrackerNotifier, JamTrackerState>(
  JamTrackerNotifier.new,
);
