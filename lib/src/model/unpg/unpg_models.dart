import 'package:vaibhav_geometer_app/src/constants.dart';
import 'package:vaibhav_geometer_app/src/model/cbt/cbt_models.dart';

class UnpgPdfEntry {
  const UnpgPdfEntry({
    required this.id,
    required this.courseCode,
    required this.courseTitle,
    required this.subject,
    required this.year,
    required this.pdfFile,
    required this.pdfRelPath,
    required this.sizeMb,
    required this.totalQuestions,
    required this.totalMarks,
  });

  final String id;
  final String courseCode;
  final String courseTitle;
  final String subject;
  final String year;
  final String pdfFile;
  final String pdfRelPath;
  final String sizeMb;
  final int totalQuestions;
  final int totalMarks;

  String get url =>
      '${AppConstants.unpgBaseUrl}/${pdfRelPath.split('/').map(Uri.encodeComponent).join('/')}';

  factory UnpgPdfEntry.fromJson(Map<String, dynamic> json) {
    return UnpgPdfEntry(
      id: (json['id'] ?? '').toString(),
      courseCode: (json['course_code'] ?? '').toString(),
      courseTitle: (json['course_title'] ?? '').toString(),
      subject: (json['subject'] ?? '').toString(),
      year: (json['year'] ?? '').toString(),
      pdfFile: (json['pdf_file'] ?? '').toString(),
      pdfRelPath: (json['pdf_rel_path'] ?? '').toString(),
      sizeMb: (json['size_mb'] ?? '0').toString(),
      totalQuestions: (json['total_questions'] is num)
          ? (json['total_questions'] as num).toInt()
          : 50,
      totalMarks: (json['total_marks'] is num) ? (json['total_marks'] as num).toInt() : 75,
    );
  }
}

class UnpgSolvedEntry {
  const UnpgSolvedEntry({this.solved = true, this.solvedAt});

  final bool solved;
  final String? solvedAt;

  Map<String, dynamic> toJson() => {'solved': solved, if (solvedAt != null) 'solvedAt': solvedAt};

  factory UnpgSolvedEntry.fromDynamic(dynamic val) {
    if (val is Map) {
      return UnpgSolvedEntry(solved: val['solved'] != false, solvedAt: val['solvedAt']?.toString());
    }
    if (val is String) return UnpgSolvedEntry(solved: true, solvedAt: val);
    return UnpgSolvedEntry(solved: val == true);
  }
}

class UnpgTrackerState {
  const UnpgTrackerState({
    this.solved = const {},
    this.difficulty = const {},
    this.scores = const {},
    this.lastUpdated,
  });

  final Map<String, UnpgSolvedEntry> solved;
  final Map<String, String> difficulty;
  final Map<String, Map<String, dynamic>> scores; // testId -> {score, total, pct, date}
  final String? lastUpdated;

  int get solvedCount => solved.values.where((v) => v.solved).length;

  int get solvedTodayCount {
    final now = DateTime.now();
    return solved.values.where((v) {
      if (!v.solved || v.solvedAt == null) return false;
      final dt = DateTime.tryParse(v.solvedAt!)?.toLocal();
      return dt != null && dt.year == now.year && dt.month == now.month && dt.day == now.day;
    }).length;
  }

  UnpgTrackerState copyWith({
    Map<String, UnpgSolvedEntry>? solved,
    Map<String, String>? difficulty,
    Map<String, Map<String, dynamic>>? scores,
    String? lastUpdated,
  }) {
    return UnpgTrackerState(
      solved: solved ?? this.solved,
      difficulty: difficulty ?? this.difficulty,
      scores: scores ?? this.scores,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}

class UnpgSubjectResult {
  const UnpgSubjectResult({
    required this.code,
    required this.title,
    required this.obtMarks,
    required this.maxMarks,
    required this.grade,
    required this.gradePoint,
    required this.extTheory,
    required this.intTheory,
    required this.extPract,
    required this.intPract,
  });

  final String code;
  final String title;
  final String obtMarks;
  final String maxMarks;
  final String grade;
  final String gradePoint;
  final String extTheory;
  final String intTheory;
  final String extPract;
  final String intPract;

  factory UnpgSubjectResult.fromJson(Map<String, dynamic> json) {
    return UnpgSubjectResult(
      code: (json['code'] ?? json['paper_code'] ?? '').toString(),
      title: (json['title'] ?? json['paper_name'] ?? '').toString(),
      obtMarks: (json['obt_marks'] ?? json['total'] ?? '-').toString(),
      maxMarks: (json['max_marks'] ?? '100').toString(),
      grade: (json['grade'] ?? '-').toString(),
      gradePoint: (json['grade_point'] ?? '-').toString(),
      extTheory: (json['ext_theory'] ?? '-').toString(),
      intTheory: (json['int_theory'] ?? '-').toString(),
      extPract: (json['ext_pract'] ?? '-').toString(),
      intPract: (json['int_pract'] ?? '-').toString(),
    );
  }
}

class UnpgStudentSemester {
  const UnpgStudentSemester({
    required this.semester,
    required this.sgpa,
    required this.cgpa,
    required this.result,
    required this.subjects,
    this.rawJson = const {},
  });

  final int semester;
  final double? sgpa;
  final double? cgpa;
  final String result;
  final List<UnpgSubjectResult> subjects;
  final Map<String, dynamic> rawJson;

  factory UnpgStudentSemester.fromJson(int sem, Map<String, dynamic> json) {
    final subs = <UnpgSubjectResult>[];
    final rawSubs = json['subjects'] ?? json['papers'];
    if (rawSubs is List) {
      for (final s in rawSubs) {
        if (s is Map<String, dynamic>) {
          subs.add(UnpgSubjectResult.fromJson(s));
        } else if (s is Map) {
          subs.add(UnpgSubjectResult.fromJson(s.map((k, v) => MapEntry(k.toString(), v))));
        }
      }
    }
    return UnpgStudentSemester(
      semester: sem,
      sgpa: (json['sgpa'] is num)
          ? (json['sgpa'] as num).toDouble()
          : double.tryParse('${json['sgpa']}'),
      cgpa: (json['cgpa'] is num)
          ? (json['cgpa'] as num).toDouble()
          : double.tryParse('${json['cgpa']}'),
      result: (json['result'] ?? json['status'] ?? '').toString(),
      subjects: subs,
      rawJson: json,
    );
  }
}

class UnpgStudent {
  const UnpgStudent({
    required this.roll,
    required this.last3,
    required this.name,
    required this.studentType,
    required this.fatherName,
    required this.motherName,
    required this.enrollmentNo,
    required this.statusDesc,
    required this.statusBadge,
    required this.semestersPresent,
    required this.latestSgpa,
    required this.finalCgpa,
    required this.totalCredits,
    required this.carryOvers,
    required this.overallCgpaRank,
    required this.pdfUrl,
    required this.semesters,
  });

  final String roll;
  final String last3;
  final String name;
  final String studentType;
  final String fatherName;
  final String motherName;
  final String enrollmentNo;
  final String statusDesc;
  final String statusBadge;
  final List<int> semestersPresent;
  final double? latestSgpa;
  final double? finalCgpa;
  final int totalCredits;
  final List<String> carryOvers;
  final int? overallCgpaRank;
  final String pdfUrl;
  final List<UnpgStudentSemester> semesters;

  String get absolutePdfUrl {
    if (pdfUrl.isEmpty) return '';
    if (pdfUrl.startsWith('http')) return pdfUrl;
    final clean = pdfUrl.startsWith('/') ? pdfUrl.substring(1) : pdfUrl;
    return '${AppConstants.unpgBaseUrl}/$clean';
  }

  factory UnpgStudent.fromJson(Map<String, dynamic> json) {
    final sems = <UnpgStudentSemester>[];
    final rawSems = json['semesters'];
    if (rawSems is Map) {
      rawSems.forEach((k, v) {
        final semNum = int.tryParse(k.toString()) ?? 0;
        if (v is Map<String, dynamic>) {
          sems.add(UnpgStudentSemester.fromJson(semNum, v));
        } else if (v is Map) {
          sems.add(
            UnpgStudentSemester.fromJson(semNum, v.map((a, b) => MapEntry(a.toString(), b))),
          );
        }
      });
    } else if (rawSems is List) {
      for (var i = 0; i < rawSems.length; i++) {
        final item = rawSems[i];
        if (item is Map) {
          final m = item.map((a, b) => MapEntry(a.toString(), b));
          final semNum = (m['semester'] is num) ? (m['semester'] as num).toInt() : i + 1;
          sems.add(UnpgStudentSemester.fromJson(semNum, m));
        }
      }
    }
    sems.sort((a, b) => a.semester.compareTo(b.semester));

    final present = <int>[];
    if (json['semesters_present'] is List) {
      for (final p in json['semesters_present'] as List) {
        if (p is num) present.add(p.toInt());
      }
    }

    final carry = <String>[];
    if (json['carry_overs'] is List) {
      for (final c in json['carry_overs'] as List) {
        carry.add(c.toString());
      }
    }

    return UnpgStudent(
      roll: (json['roll'] ?? '').toString(),
      last3: (json['last_3'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      studentType: (json['student_type'] ?? '').toString(),
      fatherName: (json['father_name'] ?? '').toString(),
      motherName: (json['mother_name'] ?? '').toString(),
      enrollmentNo: (json['enrollment_no'] ?? '').toString(),
      statusDesc: (json['status_desc'] ?? '').toString(),
      statusBadge: (json['status_badge'] ?? '').toString(),
      semestersPresent: present,
      latestSgpa: (json['latest_sgpa'] is num) ? (json['latest_sgpa'] as num).toDouble() : null,
      finalCgpa: (json['final_cgpa'] is num) ? (json['final_cgpa'] as num).toDouble() : null,
      totalCredits: (json['total_credits'] is num) ? (json['total_credits'] as num).toInt() : 0,
      carryOvers: carry,
      overallCgpaRank: (json['overall_cgpa_rank'] is num)
          ? (json['overall_cgpa_rank'] as num).toInt()
          : null,
      pdfUrl: (json['pdf_url'] ?? '').toString(),
      semesters: sems,
    );
  }
}

class UnpgSemesterProfile {
  const UnpgSemesterProfile({
    required this.semester,
    required this.roman,
    required this.totalStudents,
    required this.passed,
    required this.promoted,
    required this.absent,
    required this.failed,
    required this.passPercentage,
    required this.avgSgpa,
    required this.highSgpa,
    required this.lowSgpa,
    required this.gradesDist,
    required this.pdfUrl,
  });

  final int semester;
  final String roman;
  final int totalStudents;
  final int passed;
  final int promoted;
  final int absent;
  final int failed;
  final double passPercentage;
  final double avgSgpa;
  final double highSgpa;
  final double lowSgpa;
  final Map<String, int> gradesDist;
  final String pdfUrl;

  String get absolutePdfUrl {
    if (pdfUrl.isEmpty) return '';
    if (pdfUrl.startsWith('http')) return pdfUrl;
    final clean = pdfUrl.startsWith('/') ? pdfUrl.substring(1) : pdfUrl;
    return '${AppConstants.unpgBaseUrl}/$clean';
  }

  factory UnpgSemesterProfile.fromJson(Map<String, dynamic> json) {
    final grades = <String, int>{};
    if (json['grades_dist'] is Map) {
      (json['grades_dist'] as Map).forEach((k, v) {
        if (v is num) grades[k.toString()] = v.toInt();
      });
    }
    return UnpgSemesterProfile(
      semester: (json['semester'] is num) ? (json['semester'] as num).toInt() : 0,
      roman: (json['roman'] ?? '').toString(),
      totalStudents: (json['total_students'] is num) ? (json['total_students'] as num).toInt() : 0,
      passed: (json['passed'] is num) ? (json['passed'] as num).toInt() : 0,
      promoted: (json['promoted'] is num) ? (json['promoted'] as num).toInt() : 0,
      absent: (json['absent'] is num) ? (json['absent'] as num).toInt() : 0,
      failed: (json['failed'] is num) ? (json['failed'] as num).toInt() : 0,
      passPercentage: (json['pass_percentage'] is num)
          ? (json['pass_percentage'] as num).toDouble()
          : 0,
      avgSgpa: (json['avg_sgpa'] is num) ? (json['avg_sgpa'] as num).toDouble() : 0,
      highSgpa: (json['high_sgpa'] is num) ? (json['high_sgpa'] as num).toDouble() : 0,
      lowSgpa: (json['low_sgpa'] is num) ? (json['low_sgpa'] as num).toDouble() : 0,
      gradesDist: grades,
      pdfUrl: (json['pdf_url'] ?? '').toString(),
    );
  }
}

class UnpgTopperEntry {
  const UnpgTopperEntry({
    required this.rank,
    required this.name,
    required this.roll,
    required this.label,
    required this.scoreLabel,
    this.semester,
    this.courseCode,
  });

  final int rank;
  final String name;
  final String roll;
  final String label;
  final String scoreLabel;
  final int? semester;
  final String? courseCode;
}

class UnpgResultsData {
  const UnpgResultsData({
    required this.metadata,
    required this.students,
    required this.overallToppers,
    required this.semesterToppers,
    required this.subjectToppers,
    required this.semesterProfiles,
  });

  final Map<String, dynamic> metadata;
  final List<UnpgStudent> students;
  final List<UnpgStudent> overallToppers;
  final Map<int, List<UnpgTopperEntry>> semesterToppers;
  final List<UnpgTopperEntry> subjectToppers;
  final List<UnpgSemesterProfile> semesterProfiles;
}

class UnpgDataset {
  const UnpgDataset({
    required this.tests,
    required this.pdfManifest,
    required this.videos,
    required this.allQuestions,
  });

  final List<MockTest> tests;
  final List<UnpgPdfEntry> pdfManifest;
  final List<VideoSolution> videos;
  final List<ExamQuestion> allQuestions;

  List<String> get courseCodes => const ['MAT301F', 'MAT302F', 'MAT303F', 'PHY301F', 'PHY302F'];
  List<String> get years => const ['2025-26', '2024-25', '2023-24'];
}
