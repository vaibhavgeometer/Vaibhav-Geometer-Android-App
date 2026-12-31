import 'package:vaibhav_geometer_app/src/constants.dart';

enum ExamPortal { jam, unpg }

enum CbtMode { official, practice }

enum QuestionEvalStatus { correct, incorrect, unattempted, mta }

class VideoSolution {
  const VideoSolution({
    required this.title,
    required this.url,
    required this.ytId,
    this.courseCode = '',
    this.year = '',
    this.testId = '',
  });

  final String title;
  final String url;
  final String ytId;
  final String courseCode;
  final String year;
  final String testId;

  factory VideoSolution.fromJson(
    Map<String, dynamic> json, {
    String courseCode = '',
    String year = '',
    String testId = '',
  }) {
    return VideoSolution(
      title: (json['title'] ?? 'Video Solution').toString(),
      url: (json['url'] ?? '').toString(),
      ytId: (json['yt_id'] ?? '').toString(),
      courseCode: courseCode,
      year: year,
      testId: testId,
    );
  }
}

class ExamQuestion {
  const ExamQuestion({
    required this.id,
    required this.portal,
    required this.year,
    required this.qNum,
    required this.type,
    required this.marks,
    required this.negativeMarks,
    required this.answerKey,
    this.imageRelPath = '',
    this.questionText = '',
    this.options = const {},
    this.explanation = '',
    this.courseCode = '',
    this.topic = '',
    this.subTopic = '',
  });

  final String id;
  final ExamPortal portal;
  final String year;
  final int qNum;
  final String type; // MCQ | MSQ | NAT
  final double marks;
  final double negativeMarks;
  final String answerKey;
  final String imageRelPath;
  final String questionText;
  final Map<String, String> options;
  final String explanation;
  final String courseCode;
  final String topic;
  final String subTopic;

  String get imageUrl {
    if (imageRelPath.isEmpty) return '';
    if (imageRelPath.startsWith('http')) return imageRelPath;
    final clean = imageRelPath.startsWith('../')
        ? imageRelPath.substring(3)
        : (imageRelPath.startsWith('/') ? imageRelPath.substring(1) : imageRelPath);
    final base = portal == ExamPortal.jam ? AppConstants.jamBaseUrl : AppConstants.unpgBaseUrl;
    return '$base/$clean';
  }

  /// Strips simple HTML tags like `<strong>` and `<br>` for clean native text display.
  String get cleanExplanation {
    return explanation
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .trim();
  }

  factory ExamQuestion.fromJson(
    Map<String, dynamic> json, {
    required ExamPortal portal,
    String topic = '',
    String subTopic = '',
  }) {
    final opts = <String, String>{};
    if (json['options'] is Map) {
      (json['options'] as Map).forEach((k, v) {
        opts[k.toString()] = v.toString();
      });
    }
    return ExamQuestion(
      id: (json['id'] ?? '').toString(),
      portal: portal,
      year: (json['year'] ?? '').toString(),
      qNum: (json['q_num'] is num) ? (json['q_num'] as num).toInt() : 0,
      type: (json['type'] ?? 'MCQ').toString().toUpperCase(),
      marks: (json['marks'] is num) ? (json['marks'] as num).toDouble() : 1.0,
      negativeMarks: (json['negative_marks'] is num)
          ? (json['negative_marks'] as num).toDouble()
          : 0.0,
      answerKey: (json['answer_key'] ?? '').toString(),
      imageRelPath: (json['image'] ?? '').toString(),
      questionText: (json['question'] ?? '').toString(),
      options: opts,
      explanation: (json['explanation'] ?? '').toString(),
      courseCode: (json['course_code'] ?? '').toString(),
      topic: topic,
      subTopic: subTopic,
    );
  }
}

class MockTest {
  const MockTest({
    required this.id,
    required this.portal,
    required this.name,
    required this.category,
    required this.pattern,
    required this.totalQuestions,
    required this.totalMarks,
    required this.durationMinutes,
    required this.questions,
    this.year,
    this.yearLabel = '',
    this.era = '',
    this.eraLabel = '',
    this.courseCode = '',
    this.courseTitle = '',
    this.subject = '',
    this.mockPdfRelPath = '',
    this.videos = const [],
  });

  final String id;
  final ExamPortal portal;
  final String name;
  final String category;
  final String pattern;
  final int totalQuestions;
  final double totalMarks;
  final int durationMinutes;
  final List<ExamQuestion> questions;
  final int? year;
  final String yearLabel;
  final String era;
  final String eraLabel;
  final String courseCode;
  final String courseTitle;
  final String subject;
  final String mockPdfRelPath;
  final List<VideoSolution> videos;

  String get mockPdfUrl {
    if (mockPdfRelPath.isEmpty) return '';
    if (mockPdfRelPath.startsWith('http')) return mockPdfRelPath;
    final base = portal == ExamPortal.jam ? AppConstants.jamBaseUrl : AppConstants.unpgBaseUrl;
    return '$base/${mockPdfRelPath.split('/').map(Uri.encodeComponent).join('/')}';
  }
}

class EvaluatedQuestionResult {
  const EvaluatedQuestionResult({
    required this.question,
    required this.status,
    required this.earnedMarks,
    required this.userResponse,
  });

  final ExamQuestion question;
  final QuestionEvalStatus status;
  final double earnedMarks;
  final String userResponse;
}

class MockTestResult {
  const MockTestResult({
    required this.test,
    required this.mode,
    required this.totalMarksEarned,
    required this.maxMarks,
    required this.positiveMarks,
    required this.negativeMarks,
    required this.correctCount,
    required this.incorrectCount,
    required this.unattemptedCount,
    required this.timeSpentSeconds,
    required this.items,
  });

  final MockTest test;
  final CbtMode mode;
  final double totalMarksEarned;
  final double maxMarks;
  final double positiveMarks;
  final double negativeMarks;
  final int correctCount;
  final int incorrectCount;
  final int unattemptedCount;
  final int timeSpentSeconds;
  final List<EvaluatedQuestionResult> items;

  int get attemptedCount => correctCount + incorrectCount;
  double get accuracy => attemptedCount == 0 ? 0 : (correctCount / attemptedCount) * 100;
  double get percentage => maxMarks <= 0 ? 0 : (totalMarksEarned / maxMarks) * 100;
}

/// Exact evaluator mirroring academic/JAM/mock-test/js/results.js & UNPG results.js.
class CbtEvaluator {
  CbtEvaluator._();

  static bool evaluateNat(String? userResp, String keyStr) {
    if (userResp == null || userResp.trim().isEmpty) return false;
    final uNum = double.tryParse(userResp.trim());
    if (uNum == null || uNum.isNaN) return false;

    final cleanKey = keyStr.trim();
    final singleNum = double.tryParse(cleanKey);
    if (singleNum != null &&
        !cleanKey.toLowerCase().contains('to') &&
        !cleanKey.contains(':') &&
        !cleanKey.toLowerCase().contains('or')) {
      return (uNum - singleNum).abs() <= 0.001;
    }

    final orClauses = cleanKey.split(RegExp(r'\s+or\s+', caseSensitive: false));
    final rangeRegex = RegExp(
      r'([+-]?\d+(?:\.\d+)?)\s*(?:to|:|–|-)\s*([+-]?\d+(?:\.\d+)?)',
      caseSensitive: false,
    );

    for (final clause in orClauses) {
      final match = rangeRegex.firstMatch(clause);
      if (match != null) {
        final a = double.tryParse(match.group(1) ?? '');
        final b = double.tryParse(match.group(2) ?? '');
        if (a != null && b != null) {
          final lo = a < b ? a : b;
          final hi = a < b ? b : a;
          if (uNum >= lo - 0.001 && uNum <= hi + 0.001) return true;
        }
      } else {
        final val = double.tryParse(clause.trim());
        if (val != null && (uNum - val).abs() <= 0.001) return true;
      }
    }
    return false;
  }

  static bool evaluateMsq(List<String> userResp, String keyStr) {
    final userArr = userResp.map((s) => s.trim().toUpperCase()).where((s) => s.isNotEmpty).toList()
      ..sort();
    final keyArr =
        keyStr
            .split(RegExp(r'[;,]'))
            .map((s) => s.trim().toUpperCase())
            .where((s) => s.isNotEmpty)
            .toList()
          ..sort();
    if (userArr.isEmpty || userArr.length != keyArr.length) return false;
    for (var i = 0; i < keyArr.length; i++) {
      if (keyArr[i] != userArr[i]) return false;
    }
    return true;
  }

  static EvaluatedQuestionResult evaluateSingle(ExamQuestion q, dynamic rawResponse) {
    final key = q.answerKey.trim();
    final isMta = key.toUpperCase() == 'MTA' || key.toLowerCase().contains('marks to all');

    String formattedResp = '';
    bool hasAttempt = false;
    if (rawResponse is List<String>) {
      final sorted = [...rawResponse]..sort();
      formattedResp = sorted.join(', ');
      hasAttempt = sorted.isNotEmpty;
    } else if (rawResponse != null) {
      formattedResp = rawResponse.toString().trim();
      hasAttempt = formattedResp.isNotEmpty;
    }

    if (isMta) {
      return EvaluatedQuestionResult(
        question: q,
        status: QuestionEvalStatus.mta,
        earnedMarks: q.marks,
        userResponse: formattedResp,
      );
    }

    if (!hasAttempt) {
      return EvaluatedQuestionResult(
        question: q,
        status: QuestionEvalStatus.unattempted,
        earnedMarks: 0,
        userResponse: '',
      );
    }

    bool correct = false;
    if (q.type == 'MCQ') {
      correct = formattedResp.toUpperCase() == key.toUpperCase();
    } else if (q.type == 'MSQ') {
      final list = rawResponse is List<String>
          ? rawResponse
          : formattedResp.split(',').map((e) => e.trim()).toList();
      correct = evaluateMsq(list, key);
    } else if (q.type == 'NAT') {
      correct = evaluateNat(formattedResp, key);
    }

    return EvaluatedQuestionResult(
      question: q,
      status: correct ? QuestionEvalStatus.correct : QuestionEvalStatus.incorrect,
      earnedMarks: correct ? q.marks : -q.negativeMarks.abs(),
      userResponse: formattedResp,
    );
  }

  static MockTestResult evaluateTest({
    required MockTest test,
    required CbtMode mode,
    required Map<int, dynamic> responses,
    required int timeSpentSeconds,
  }) {
    double earned = 0;
    double positive = 0;
    double negative = 0;
    int correct = 0;
    int incorrect = 0;
    int unattempted = 0;
    final items = <EvaluatedQuestionResult>[];

    for (var i = 0; i < test.questions.length; i++) {
      final res = evaluateSingle(test.questions[i], responses[i]);
      items.add(res);
      earned += res.earnedMarks;
      switch (res.status) {
        case QuestionEvalStatus.correct:
        case QuestionEvalStatus.mta:
          correct++;
          positive += res.earnedMarks;
        case QuestionEvalStatus.incorrect:
          incorrect++;
          negative += res.earnedMarks.abs();
        case QuestionEvalStatus.unattempted:
          unattempted++;
      }
    }

    final maxMarks = test.totalMarks > 0
        ? test.totalMarks
        : test.questions.fold<double>(0, (sum, q) => sum + q.marks);

    return MockTestResult(
      test: test,
      mode: mode,
      totalMarksEarned: earned,
      maxMarks: maxMarks,
      positiveMarks: positive,
      negativeMarks: negative,
      correctCount: correct,
      incorrectCount: incorrect,
      unattemptedCount: unattempted,
      timeSpentSeconds: timeSpentSeconds,
      items: items,
    );
  }
}
