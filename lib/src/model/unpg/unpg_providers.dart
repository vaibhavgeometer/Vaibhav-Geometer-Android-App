import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaibhav_geometer_app/src/constants.dart';
import 'package:vaibhav_geometer_app/src/model/cbt/cbt_models.dart';
import 'package:vaibhav_geometer_app/src/model/settings/app_settings.dart';
import 'package:vaibhav_geometer_app/src/model/unpg/unpg_models.dart';

final unpgDatasetProvider = FutureProvider<UnpgDataset>((ref) async {
  final results = await Future.wait([
    rootBundle.loadString('assets/data/unpg_tests.json'),
    rootBundle.loadString('assets/data/unpg_pdf_manifest.json'),
  ]);

  final rawTests = jsonDecode(results[0]) as Map<String, dynamic>;
  final rawPdfs = jsonDecode(results[1]) as List<dynamic>;

  final tests = <MockTest>[];
  final videos = <VideoSolution>[];
  final allQuestions = <ExamQuestion>[];

  rawTests.forEach((id, value) {
    if (value is! Map<String, dynamic>) return;
    final courseCode = (value['course_code'] ?? '').toString();
    final courseTitle = (value['course_title'] ?? '').toString();
    final yearLabel = (value['year'] ?? '').toString();
    final subject = (value['subject'] ?? '').toString();

    final testVideos = <VideoSolution>[];
    if (value['videos'] is List) {
      for (final rv in value['videos'] as List) {
        if (rv is Map<String, dynamic>) {
          final vs = VideoSolution.fromJson(
            rv,
            courseCode: courseCode,
            year: yearLabel,
            testId: id,
          );
          testVideos.add(vs);
          videos.add(vs);
        }
      }
    }

    final questions = <ExamQuestion>[];
    if (value['questions'] is List) {
      for (final rq in value['questions'] as List) {
        if (rq is Map<String, dynamic>) {
          final q = ExamQuestion.fromJson(
            rq,
            portal: ExamPortal.unpg,
            topic: subject,
            subTopic: courseTitle,
          );
          questions.add(q);
          allQuestions.add(q);
        }
      }
    }

    tests.add(
      MockTest(
        id: id,
        portal: ExamPortal.unpg,
        name: (value['name'] ?? id).toString(),
        category: subject,
        pattern: (value['pattern'] ?? '50 MCQs (+1.5 Marks, No Negative)').toString(),
        totalQuestions: (value['total_questions'] is num)
            ? (value['total_questions'] as num).toInt()
            : questions.length,
        totalMarks: (value['total_marks'] is num)
            ? (value['total_marks'] as num).toDouble()
            : questions.length * 1.5,
        durationMinutes: (value['duration_minutes'] is num)
            ? (value['duration_minutes'] as num).toInt()
            : 90,
        questions: questions,
        yearLabel: yearLabel,
        courseCode: courseCode,
        courseTitle: courseTitle,
        subject: subject,
        videos: testVideos,
      ),
    );
  });

  final pdfManifest = rawPdfs.whereType<Map<String, dynamic>>().map(UnpgPdfEntry.fromJson).toList();

  return UnpgDataset(
    tests: tests,
    pdfManifest: pdfManifest,
    videos: videos,
    allQuestions: allQuestions,
  );
});

final unpgResultsProvider = FutureProvider<UnpgResultsData>((ref) async {
  final raw = await rootBundle.loadString('assets/data/unpg_results.json');
  final map = jsonDecode(raw) as Map<String, dynamic>;

  final metadata = (map['metadata'] is Map<String, dynamic>)
      ? map['metadata'] as Map<String, dynamic>
      : <String, dynamic>{};

  final students = <UnpgStudent>[];
  if (map['students'] is List) {
    for (final s in map['students'] as List) {
      if (s is Map<String, dynamic>) {
        students.add(UnpgStudent.fromJson(s));
      }
    }
  }

  final overallToppers = [...students]
    ..sort((a, b) {
      final ra = a.overallCgpaRank ?? 9999;
      final rb = b.overallCgpaRank ?? 9999;
      if (ra != rb) return ra.compareTo(rb);
      return (b.finalCgpa ?? 0).compareTo(a.finalCgpa ?? 0);
    });

  final semesterToppers = <int, List<UnpgTopperEntry>>{};
  if (map['semester_toppers'] is Map) {
    (map['semester_toppers'] as Map).forEach((k, list) {
      final sem = int.tryParse(k.toString()) ?? 0;
      final entries = <UnpgTopperEntry>[];
      if (list is List) {
        for (final item in list) {
          if (item is Map) {
            final sgpa = item['sgpa'];
            entries.add(
              UnpgTopperEntry(
                rank: (item['rank'] is num) ? (item['rank'] as num).toInt() : 0,
                name: (item['name'] ?? '').toString(),
                roll: (item['roll'] ?? '').toString(),
                label: 'Sem $sem • ${(item['result'] ?? '').toString()}',
                scoreLabel: sgpa != null ? 'SGPA $sgpa' : '—',
                semester: sem,
              ),
            );
          }
        }
      }
      semesterToppers[sem] = entries;
    });
  }

  final subjectToppers = <UnpgTopperEntry>[];
  if (map['subject_toppers'] is List) {
    for (final item in map['subject_toppers'] as List) {
      if (item is Map) {
        final top = item['top_student'] is Map ? item['top_student'] as Map : const {};
        final sem = (item['semester'] is num) ? (item['semester'] as num).toInt() : 0;
        final code = (item['code'] ?? '').toString();
        final title = (item['title'] ?? '').toString();
        subjectToppers.add(
          UnpgTopperEntry(
            rank: 1,
            name: (top['name'] ?? '').toString(),
            roll: (top['roll'] ?? '').toString(),
            label: '$code • $title (Sem $sem)',
            scoreLabel: '${item['high_score'] ?? '-'} (${top['grade'] ?? '-'})',
            semester: sem,
            courseCode: code,
          ),
        );
      }
    }
  }

  final semesterProfiles = <UnpgSemesterProfile>[];
  if (map['semester_profiles'] is List) {
    for (final item in map['semester_profiles'] as List) {
      if (item is Map<String, dynamic>) {
        semesterProfiles.add(UnpgSemesterProfile.fromJson(item));
      }
    }
  }

  return UnpgResultsData(
    metadata: metadata,
    students: students,
    overallToppers: overallToppers,
    semesterToppers: semesterToppers,
    subjectToppers: subjectToppers,
    semesterProfiles: semesterProfiles,
  );
});

class UnpgTrackerNotifier extends Notifier<UnpgTrackerState> {
  @override
  UnpgTrackerState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final rawTracker = prefs.getString(AppConstants.prefUnpgTracker);
    final rawScores = prefs.getString(AppConstants.prefUnpgScores);

    final solved = <String, UnpgSolvedEntry>{};
    final difficulty = <String, String>{};
    String? lastUpdated;

    if (rawTracker != null && rawTracker.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawTracker) as Map<String, dynamic>;
        lastUpdated = decoded['lastUpdated']?.toString();
        if (decoded['solved'] is Map) {
          (decoded['solved'] as Map).forEach((k, v) {
            final entry = UnpgSolvedEntry.fromDynamic(v);
            if (entry.solved) solved[k.toString()] = entry;
          });
        }
        if (decoded['difficulty'] is Map) {
          (decoded['difficulty'] as Map).forEach((k, v) {
            if (v != null && v.toString().isNotEmpty) {
              difficulty[k.toString()] = v.toString();
            }
          });
        }
      } catch (_) {}
    }

    final scores = <String, Map<String, dynamic>>{};
    if (rawScores != null && rawScores.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawScores) as Map<String, dynamic>;
        decoded.forEach((k, v) {
          if (v is Map) {
            scores[k] = v.map((a, b) => MapEntry(a.toString(), b));
          }
        });
      } catch (_) {}
    }

    return UnpgTrackerState(
      solved: solved,
      difficulty: difficulty,
      scores: scores,
      lastUpdated: lastUpdated,
    );
  }

  Future<void> _persist() async {
    final prefs = ref.read(sharedPreferencesProvider);
    final trackerJson = {
      'solved': state.solved.map((k, v) => MapEntry(k, v.toJson())),
      'difficulty': state.difficulty,
      'lastUpdated': state.lastUpdated ?? DateTime.now().toIso8601String(),
    };
    await prefs.setString(AppConstants.prefUnpgTracker, jsonEncode(trackerJson));
    await prefs.setString(AppConstants.prefUnpgScores, jsonEncode(state.scores));
  }

  Future<void> toggleSolved(String qId) async {
    final updated = Map<String, UnpgSolvedEntry>.from(state.solved);
    if (updated.containsKey(qId)) {
      updated.remove(qId);
    } else {
      updated[qId] = UnpgSolvedEntry(solved: true, solvedAt: DateTime.now().toIso8601String());
    }
    state = state.copyWith(solved: updated, lastUpdated: DateTime.now().toIso8601String());
    await _persist();
  }

  Future<void> setDifficulty(String qId, String? level) async {
    final updated = Map<String, String>.from(state.difficulty);
    if (level == null || level.isEmpty) {
      updated.remove(qId);
    } else {
      updated[qId] = level;
    }
    state = state.copyWith(difficulty: updated, lastUpdated: DateTime.now().toIso8601String());
    await _persist();
  }

  Future<void> recordScore(String testId, double earned, double maxMarks) async {
    final pct = maxMarks > 0 ? (earned / maxMarks) * 100 : 0;
    final updated = Map<String, Map<String, dynamic>>.from(state.scores)
      ..[testId] = {
        'score': double.parse(earned.toStringAsFixed(2)),
        'total': maxMarks,
        'pct': double.parse(pct.toStringAsFixed(1)),
        'date': DateTime.now().toIso8601String(),
      };
    state = state.copyWith(scores: updated, lastUpdated: DateTime.now().toIso8601String());
    await _persist();
  }

  Future<void> applyCloudState({
    required Map<String, UnpgSolvedEntry> solved,
    required Map<String, String> difficulty,
    required Map<String, Map<String, dynamic>> scores,
    required String? lastUpdated,
  }) async {
    state = UnpgTrackerState(
      solved: solved,
      difficulty: difficulty,
      scores: scores,
      lastUpdated: lastUpdated ?? DateTime.now().toIso8601String(),
    );
    await _persist();
  }
}

final unpgTrackerProvider = NotifierProvider<UnpgTrackerNotifier, UnpgTrackerState>(
  UnpgTrackerNotifier.new,
);
