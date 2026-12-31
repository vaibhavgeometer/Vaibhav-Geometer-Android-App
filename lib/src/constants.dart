/// App-wide constants matching https://vaibhavgeometer.github.io/
class AppConstants {
  AppConstants._();

  static const String appName = 'Vaibhav Geometer';
  static const String appTagline = 'Mathematics • Academic Portals • Digital Art';
  static const String appVersion = '1.0.0';
  static const String authorName = 'Vaibhav Priyadarshi';
  static const String authorHandle = 'vaibhavgeometer';
  static const String authorEmail = 'vaibhav27182@gmail.com';
  static const String websiteBaseUrl = 'https://vaibhavgeometer.github.io';
  static const String jamBaseUrl = '$websiteBaseUrl/academic/JAM';
  static const String unpgBaseUrl = '$websiteBaseUrl/academic/UNPG';
  static const String cuetBaseUrl = '$websiteBaseUrl/academic/CUET-PG';
  static const String githubProfileUrl = 'https://github.com/vaibhavgeometer';
  static const String linktreeUrl = 'https://linktr.ee/vaibhavgeometer';
  static const String gamesUrl = 'https://vaibhavgames.github.io/';
  static const String defaultSyncApiUrl =
      'https://jam-cloud-sync.vaibhav27182.workers.dev/api/sync';

  // Official IIT JAM 2027 Examination Date: Sunday, 14 Feb 2027, 09:30 AM IST (UTC+05:30)
  static final DateTime jam2027ExamDate = DateTime.parse('2027-02-14T09:30:00+05:30');
  static const String jamCalendarUrl =
      'https://calendar.google.com/calendar/render?action=TEMPLATE'
      '&text=IIT+JAM+2027+Mathematics+(MA)+Exam'
      '&dates=20270214T040000Z/20270214T070000Z'
      '&details=IIT+JAM+2027+Mathematics+(MA)+Forenoon+Session+(09:30+AM+-+12:30+PM+IST).+Official+Portal:+https://vaibhavgeometer.github.io/'
      '&location=IIT+JAM+Examination+Centre';

  // JAM Key PDFs
  static const String jamSyllabusPdf = '$jamBaseUrl/assets/Syllabus.pdf';
  static const String jamOriginalPyqsPdf = '$jamBaseUrl/assets/MA2005-2026_Original_PYQs.pdf';
  static const String jamAnalyticsReportPdf =
      '$jamBaseUrl/assets/IIT_JAM_MA_Project_Statistics_and_Analytics_Report.pdf';
  static const String unpgSyllabusPdf = '$unpgBaseUrl/5th-sem/5th%20Sem%20Syllabus.pdf';

  // JAM Answer Key PDFs (2005-2026)
  static const List<Map<String, String>> jamAnswerKeys = [
    {'label': 'MA 2026 Key', 'file': 'MA2026_Key.pdf'},
    {'label': 'MA 2025 Key', 'file': 'MA2025_Key.pdf'},
    {'label': 'MA 2024 Key', 'file': 'MA2024_Key.pdf'},
    {'label': 'MA 2023 Key', 'file': 'MA2023_Key.pdf'},
    {'label': 'MA 2022 Key', 'file': 'MA2022_Key.pdf'},
    {'label': 'MA 2021 Key', 'file': 'MA2021_Key.pdf'},
    {'label': 'MA 2020 Key', 'file': 'MA2020_Key.pdf'},
    {'label': 'MA 2019 Key', 'file': 'MA2019_Key.pdf'},
    {'label': 'MA 2018 Key', 'file': 'MA2018_Key.pdf'},
    {'label': 'MA 2017 Key', 'file': 'MA2017_Key.pdf'},
    {'label': 'MA 2016 Key', 'file': 'MA2016_Key.pdf'},
    {'label': 'MA 2015 Key', 'file': 'MA2015_Key.pdf'},
    {'label': 'MA 2014 Key', 'file': 'MA2014_Key.pdf'},
    {'label': 'MA 2005–2013 Key', 'file': 'MA2005-2013_Key.pdf'},
  ];

  // CUET-PG Archive PDFs
  static const List<Map<String, String>> cuetPapers = [
    {
      'year': '2026',
      'title': 'CUET-PG 2026 Mathematics',
      'size': '4.1 MB',
      'url': '$cuetBaseUrl/2026.pdf',
      'description': 'Official NTA CUET-PG Mathematics (SCQP19) 2026 Question Paper PDF.',
    },
    {
      'year': '2025',
      'title': 'CUET-PG 2025 Mathematics',
      'size': '7.6 MB',
      'url': '$cuetBaseUrl/2025.pdf',
      'description': 'Official NTA CUET-PG Mathematics (SCQP19) 2025 Question Paper PDF.',
    },
    {
      'year': '2024',
      'title': 'CUET-PG 2024 Mathematics',
      'size': '3.0 MB',
      'url': '$cuetBaseUrl/2024.pdf',
      'description': 'Official NTA CUET-PG Mathematics (SCQP19) 2024 Question Paper PDF.',
    },
  ];

  // UNPG 5th Semester Exam Timetable (Academic Session 2026-27, Revised Notice 08 Dec 2026)
  static const List<Map<String, String>> unpgTimetable = [
    {
      'code': 'MAT301F',
      'title': 'Ring Theory & Linear Algebra',
      'dateLabel': '18 Dec 2026 (Fri)',
      'timeLabel': '11:30 AM – 01:00 PM',
      'isoStart': '2026-12-18T11:30:00+05:30',
      'durationMin': '90',
      'note': 'Shift 1 of 2; 1-hour gap before MAT302F (02:00 PM).',
    },
    {
      'code': 'MAT302F',
      'title': 'Tensor Analysis',
      'dateLabel': '18 Dec 2026 (Fri)',
      'timeLabel': '02:00 PM – 03:30 PM',
      'isoStart': '2026-12-18T14:00:00+05:30',
      'durationMin': '90',
      'note': 'Shift 2 of 2; 1-hour gap after MAT301F (ends 01:00 PM).',
    },
    {
      'code': 'PHY301F',
      'title': 'Classical & Statistical Mechanics',
      'dateLabel': '19 Dec 2026 (Sat)',
      'timeLabel': '09:00 AM – 10:30 AM',
      'isoStart': '2026-12-19T09:00:00+05:30',
      'durationMin': '90',
      'note': 'Shift 1 of 2; 1-hour gap before MAT303F (11:30 AM).',
    },
    {
      'code': 'MAT303F',
      'title': 'Differential Geometry',
      'dateLabel': '19 Dec 2026 (Sat)',
      'timeLabel': '11:30 AM – 01:00 PM',
      'isoStart': '2026-12-19T11:30:00+05:30',
      'durationMin': '90',
      'note': 'Shift 2 of 2; 1-hour gap after PHY301F (ends 10:30 AM).',
    },
    {
      'code': 'PHY302F',
      'title': 'Quantum Mechanics & Spectroscopy',
      'dateLabel': '21 Dec 2026 (Mon)',
      'timeLabel': '09:00 AM – 10:30 AM',
      'isoStart': '2026-12-21T09:00:00+05:30',
      'durationMin': '90',
      'note': 'Final theory exam after a 1-day gap.',
    },
    {
      'code': 'PHY303F',
      'title': 'Physics Practical Examination',
      'dateLabel': '02 Dec 2026 (Wed)',
      'timeLabel': '08:00 AM Reporting',
      'isoStart': '2026-12-02T08:00:00+05:30',
      'durationMin': '180',
      'note': 'Bring Practical File; pre-exam attendance on 30 Nov & 01 Dec at 10:00 AM.',
    },
  ];

  // Open-source GitHub repositories featured on portfolio
  static const List<Map<String, String>> featuredRepos = [
    {
      'name': 'vaibhavgeometer.github.io',
      'description': 'Personal portfolio & academic ecosystem: IIT JAM MA (885 PYQs, 58 mocks, CBT, analytics), UNPG Sem V (750 MCQs & results), CUET-PG & art gallery.',
      'language': 'HTML / JS / Python',
      'url': 'https://github.com/vaibhavgeometer/vaibhavgeometer.github.io',
    },
    {
      'name': 'DDU-Result-Finder',
      'description': 'Fast lookup & analysis tools for Deen Dayal Upadhyaya Gorakhpur University (DDUGU) semester examination results.',
      'language': 'Python / Web',
      'url': 'https://github.com/vaibhavgeometer/DDU-Result-Finder',
    },
    {
      'name': 'Vaibhav-Learns-Coding',
      'description': 'Programming exercises, mathematical scripts, and learning projects exploring algorithms and software engineering.',
      'language': 'Python / C',
      'url': 'https://github.com/vaibhavgeometer/Vaibhav-Learns-Coding',
    },
    {
      'name': 'Vaibhav-Geometer-Android-App',
      'description': 'This native Flutter Android companion app with full offline datasets, CBT exam simulator, live cloud sync, and analytics.',
      'language': 'Flutter / Dart',
      'url': 'https://github.com/vaibhavgeometer/Vaibhav-Geometer-Android-App',
    },
  ];

  // Digital Art Gallery metadata
  static const List<Map<String, String>> artworks = [
    {
      'asset': 'assets/images/art/artwork_1.jpg',
      'title': 'Geometric Color Partition',
      'tag': 'Geometric Art',
      'description': 'Curvilinear spherical partition with interlocking boundaries creating harmonic colored fields across the spectrum.',
    },
    {
      'asset': 'assets/images/art/artwork_2.jpg',
      'title': 'Sunny Landscape & Tower',
      'tag': 'Digital Illustration',
      'description': 'Bright sunny landscape with soaring birds, rolling green hills, hillside house, and an expressive colorful tower.',
    },
    {
      'asset': 'assets/images/art/artwork_3.jpg',
      'title': 'Cosmic Orbits & Planets',
      'tag': 'Cosmic Digital Art',
      'description': 'Celestial system illustration with a radiant central sun, gravitational orbits, multi-hued planets, and starry void.',
    },
    {
      'asset': 'assets/images/art/artwork_4.png',
      'title': 'Geometric Lines & Ellipses',
      'tag': 'Abstract Geometry',
      'description': 'Constructivist geometric composition of intersecting linear planes, overlapping ellipses, and vibrant chromatic partitions on an azure field.',
    },
  ];

  // Canonical 5-tier difficulty IDs (shared by JAM & UNPG)
  static const List<String> difficultyIds = ['very_easy', 'easy', 'medium', 'hard', 'hardest'];

  // SharedPreferences keys (mirrors website storage schema)
  static const String prefThemeMode = 'vg_theme_mode';
  static const String prefHaptics = 'vg_haptics_enabled';
  static const String prefTargetDailyPace = 'vg_target_daily_pace';
  static const String prefJamTracker = 'jam_pyq_user_tracker_v1';
  static const String prefJamScores = 'jam_scores_map_v1';
  static const String prefUnpgTracker = 'sem_pyq_user_tracker_v1';
  static const String prefUnpgScores = 'sem_scores_map_v1';
  static const String prefSyncCode = 'site_cloud_sync_code';
  static const String prefSyncApiUrl = 'site_cloud_sync_api_url';
  static const String prefSyncLastTime = 'site_cloud_sync_last_time';
  static const String prefSyncAutoEnabled = 'site_cloud_sync_auto_enabled';
  static const String prefSyncWriteTokens = 'site_cloud_sync_write_tokens';
  static const String prefSyncRevisions = 'site_cloud_sync_revisions';
}
