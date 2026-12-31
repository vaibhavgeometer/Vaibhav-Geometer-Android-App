import 'package:vaibhav_geometer_app/src/constants.dart';
import 'package:vaibhav_geometer_app/src/model/cbt/cbt_models.dart';

class JamPyqMeta {
  const JamPyqMeta({
    required this.year,
    required this.questionNumber,
    required this.answer,
    required this.topic,
    required this.subTopic,
  });

  final int year;
  final int questionNumber;
  final String answer;
  final String topic;
  final String subTopic;

  String get id => 'JAM_${year}_Q$questionNumber';
  bool get isOutOfSyllabus =>
      topic.toLowerCase().contains('out of syllabus') ||
      subTopic.toLowerCase().contains('out of syllabus');

  factory JamPyqMeta.fromJson(Map<String, dynamic> json) {
    return JamPyqMeta(
      year: (json['year'] is num) ? (json['year'] as num).toInt() : 0,
      questionNumber: (json['question_number'] is num)
          ? (json['question_number'] as num).toInt()
          : 0,
      answer: (json['answer'] ?? '').toString(),
      topic: (json['topic'] ?? 'General').toString(),
      subTopic: (json['sub_topic'] ?? 'Other').toString(),
    );
  }
}

class JamPdfEntry {
  const JamPdfEntry({
    required this.id,
    required this.name,
    required this.filename,
    required this.questions,
    required this.pages,
    required this.sizeMb,
  });

  final String id;
  final String name;
  final String filename;
  final int questions;
  final int pages;
  final double sizeMb;

  String get url =>
      '${AppConstants.jamBaseUrl}/assets/Mock%20Tests_PDF/${Uri.encodeComponent(filename)}';

  bool get isYearPaper => RegExp(r'^\d{4}$').hasMatch(id);
  bool get isOutOfSyllabus => id.toLowerCase().contains('out_of_syllabus');

  factory JamPdfEntry.fromJson(Map<String, dynamic> json) {
    return JamPdfEntry(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      filename: (json['filename'] ?? '').toString(),
      questions: (json['questions'] is num) ? (json['questions'] as num).toInt() : 0,
      pages: (json['pages'] is num) ? (json['pages'] as num).toInt() : 0,
      sizeMb: (json['size_mb'] is num) ? (json['size_mb'] as num).toDouble() : 0.0,
    );
  }
}

class JamQuestionTrackEntry {
  const JamQuestionTrackEntry({
    this.solved = false,
    this.solvedAt,
    this.difficulty,
    this.unnecessary = false,
  });

  final bool solved;
  final String? solvedAt;
  final String? difficulty;
  final bool unnecessary;

  JamQuestionTrackEntry copyWith({
    bool? solved,
    String? solvedAt,
    bool clearSolvedAt = false,
    String? difficulty,
    bool clearDifficulty = false,
    bool? unnecessary,
  }) {
    return JamQuestionTrackEntry(
      solved: solved ?? this.solved,
      solvedAt: clearSolvedAt ? null : (solvedAt ?? this.solvedAt),
      difficulty: clearDifficulty ? null : (difficulty ?? this.difficulty),
      unnecessary: unnecessary ?? this.unnecessary,
    );
  }

  Map<String, dynamic> toJson() => {
    'solved': solved,
    if (solvedAt != null) 'solvedAt': solvedAt,
    if (difficulty != null) 'difficulty': difficulty,
    if (unnecessary) 'unnecessary': true,
  };

  factory JamQuestionTrackEntry.fromJson(Map<String, dynamic> json) {
    return JamQuestionTrackEntry(
      solved: json['solved'] == true,
      solvedAt: json['solvedAt']?.toString(),
      difficulty: json['difficulty']?.toString(),
      unnecessary: json['unnecessary'] == true,
    );
  }
}

class JamTrackerState {
  const JamTrackerState({
    this.questions = const {},
    this.scores = const {},
    this.oosMarkedUnnecessary = false,
    this.lastUpdated,
  });

  final Map<String, JamQuestionTrackEntry> questions;
  final Map<String, String> scores; // e.g. "2026": "54.33/100"
  final bool oosMarkedUnnecessary;
  final String? lastUpdated;

  int get solvedCount => questions.values.where((q) => q.solved).length;

  int get solvedTodayCount {
    final now = DateTime.now();
    final todayPrefix =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    return questions.values.where((q) {
      if (!q.solved || q.solvedAt == null) return false;
      final dt = DateTime.tryParse(q.solvedAt!)?.toLocal();
      if (dt == null) return q.solvedAt!.startsWith(todayPrefix);
      return dt.year == now.year && dt.month == now.month && dt.day == now.day;
    }).length;
  }

  int get currentStreakDays {
    final daySet = <String>{};
    for (final q in questions.values) {
      if (q.solved && q.solvedAt != null) {
        final dt = DateTime.tryParse(q.solvedAt!)?.toLocal();
        if (dt != null) {
          daySet.add('${dt.year}-${dt.month}-${dt.day}');
        }
      }
    }
    if (daySet.isEmpty) return 0;
    var streak = 0;
    var cursor = DateTime.now();
    // Allow streak to stay alive if user hasn't solved today yet, as long as yesterday is present.
    if (!daySet.contains('${cursor.year}-${cursor.month}-${cursor.day}')) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    while (daySet.contains('${cursor.year}-${cursor.month}-${cursor.day}')) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  Map<String, int> solvedByLastNDays(int days) {
    final now = DateTime.now();
    final out = <String, int>{};
    for (var i = days - 1; i >= 0; i--) {
      final d = now.subtract(Duration(days: i));
      final k = '${d.month}/${d.day}';
      out[k] = 0;
    }
    for (final q in questions.values) {
      if (!q.solved || q.solvedAt == null) continue;
      final dt = DateTime.tryParse(q.solvedAt!)?.toLocal();
      if (dt == null) continue;
      final diff = DateTime(
        now.year,
        now.month,
        now.day,
      ).difference(DateTime(dt.year, dt.month, dt.day)).inDays;
      if (diff >= 0 && diff < days) {
        final k = '${dt.month}/${dt.day}';
        out[k] = (out[k] ?? 0) + 1;
      }
    }
    return out;
  }

  JamTrackerState copyWith({
    Map<String, JamQuestionTrackEntry>? questions,
    Map<String, String>? scores,
    bool? oosMarkedUnnecessary,
    String? lastUpdated,
  }) {
    return JamTrackerState(
      questions: questions ?? this.questions,
      scores: scores ?? this.scores,
      oosMarkedUnnecessary: oosMarkedUnnecessary ?? this.oosMarkedUnnecessary,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}

class JamDataset {
  const JamDataset({
    required this.tests,
    required this.pyqs,
    required this.pyqById,
    required this.pdfManifest,
    required this.allQuestionsById,
  });

  final List<MockTest> tests;
  final List<JamPyqMeta> pyqs;
  final Map<String, JamPyqMeta> pyqById;
  final List<JamPdfEntry> pdfManifest;
  final Map<String, ExamQuestion> allQuestionsById;

  List<MockTest> get yearTests =>
      tests.where((t) => t.year != null).toList()
        ..sort((a, b) => (b.year ?? 0).compareTo(a.year ?? 0));

  List<MockTest> get eraSubtopicTests =>
      tests.where((t) => t.year == null && t.era.isNotEmpty).toList();

  List<MockTest> get archiveTopicTests =>
      tests.where((t) => t.year == null && t.era.isEmpty).toList();

  List<String> get topics {
    final set = <String>{};
    for (final p in pyqs) {
      set.add(p.topic);
    }
    final list = set.toList()..sort();
    return list;
  }

  Map<String, int> get topicCounts {
    final m = <String, int>{};
    for (final p in pyqs) {
      m[p.topic] = (m[p.topic] ?? 0) + 1;
    }
    return m;
  }

  Map<String, int> get subTopicCounts {
    final m = <String, int>{};
    for (final p in pyqs) {
      m[p.subTopic] = (m[p.subTopic] ?? 0) + 1;
    }
    return m;
  }

  Map<int, int> get questionsPerYear {
    final m = <int, int>{};
    for (final p in pyqs) {
      m[p.year] = (m[p.year] ?? 0) + 1;
    }
    final sortedKeys = m.keys.toList()..sort();
    return {for (final k in sortedKeys) k: m[k]!};
  }
}
