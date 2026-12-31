/// App-wide constants matching https://vaibhavgeometer.github.io/
class AppConstants {
  AppConstants._();

  static const String appName = 'Vaibhav Geometer';
  static const String appTagline = 'Math, Chess, Coding, Vibecoding, Badminton, Football, Philosophy';
  static const String appVersion = '1.2.2';
  static const String authorName = 'Vaibhav Priyadarshi';
  static const String authorHandle = 'vaibhavgeometer';
  static const String authorEmail = 'vaibhav27182@gmail.com';
  static const String websiteBaseUrl = 'https://vaibhavgeometer.github.io';
  static const String jamBaseUrl = '$websiteBaseUrl/academic/JAM';
  static const String unpgBaseUrl = '$websiteBaseUrl/academic/UNPG';
  static const String cuetBaseUrl = '$websiteBaseUrl/academic/CUET-PG';
  static const String githubProfileUrl = 'https://github.com/vaibhavgeometer';
  static const String androidRepoUrl = 'https://github.com/vaibhavgeometer/Vaibhav-Geometer-Android-App';
  static const String androidLatestReleaseUrl = '$androidRepoUrl/releases/latest';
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
  static const String unpgSem6MathSyllabusPdf =
      '$unpgBaseUrl/6th-sem/Math_6th_Sem_Syllabus.pdf';
  static const String unpgSem6PhysicsSyllabusPdf =
      '$unpgBaseUrl/6th-sem/Physics_6th_Sem_Syllabus.pdf';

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
      'description': 'Flutter Android app with full vaibhavgeometer.github.io parity across academic portals, exams, and gallery.',
      'language': 'Flutter / Dart',
      'url': 'https://github.com/vaibhavgeometer/Vaibhav-Geometer-Android-App',
    },
    {
      'name': 'vaibhavgames/vaibhavgames.github.io',
      'description': 'Web portal for Vaibhav Games featuring interactive browser games and board game experiences.',
      'language': 'JavaScript',
      'url': 'https://github.com/vaibhavgames/vaibhavgames.github.io',
    },
    {
      'name': 'vaibhavgames/Vaibhav-Games-Android-App',
      'description': 'Android application bringing Vaibhav Games to mobile devices.',
      'language': 'JavaScript',
      'url': 'https://github.com/vaibhavgames/Vaibhav-Games-Android-App',
    },
  ];

  // UNPG Semester VI (Active, 2026–2027) Course Matrix
  static const List<Map<String, dynamic>> unpgSem6Courses = [
    {
      'code': 'MAT 304F',
      'subject': 'Mathematics',
      'type': 'Core · 4 Credits',
      'isPractical': false,
      'title': 'Metric Spaces and Complex Analysis',
      'description':
          'Foundations of metric spaces (open/closed sets, completeness, Banach fixed point theorem, compactness, connectedness) and complex analysis (analytic functions, Cauchy–Riemann equations, contour integration, series, residues).',
      'metaLeft': 'Theory (L-T-P: 4-0-0)',
      'metaRight': '25 Internal + 75 External',
      'pdfUrl': unpgSem6MathSyllabusPdf,
      'pdfLabel': 'Math 6th Sem Syllabus (PDF · 466 KB)',
      'pdfFilename': 'Math_6th_Sem_Syllabus.pdf',
      'parts': [
        {
          'label': 'Part A — Metric Spaces',
          'items': [
            'Unit I: Metric spaces, pseudo-metric, open/closed spheres, neighborhoods, interior, exterior, boundary, limit points, closure, dense & separable spaces.',
            'Unit II: Subspaces, sequences & convergence, Cauchy sequences, complete metric spaces, isometry.',
            'Unit III: Continuous & uniformly continuous mappings, homeomorphism, contraction mapping, Banach fixed point theorem.',
            'Unit IV: Compactness, finite intersection property, sequential compactness, separated sets, connectedness & components.',
          ],
        },
        {
          'label': 'Part B — Complex Analysis',
          'items': [
            'Unit V: Complex numbers, stereographic projection, continuity & differentiability, analytic functions, Cauchy–Riemann equations, harmonic functions.',
            'Unit VI: Complex integration, Cauchy–Goursat theorem, Cauchy’s integral formula & derivatives, Cauchy’s inequality, Liouville’s theorem.',
            'Unit VII: Convergence tests for series (comparison, integral, ratio, root, Raabe’s, De Morgan, Cauchy’s condensation), Taylor & Laurent series.',
            'Unit VIII: Zeros & poles, isolated singularities, residues, residue at infinity, Cauchy’s residue theorem, improper & trigonometric integrals.',
          ],
        },
      ],
    },
    {
      'code': 'MAT 305F',
      'subject': 'Mathematics',
      'type': 'Core · 4 Credits',
      'isPractical': false,
      'title': 'Numerical Analysis and Operations Research',
      'description':
          'Numerical techniques for interpolation, root-finding, linear systems, differentiation, integration, and ODEs, paired with linear programming, Simplex, duality, transportation, assignment, and game theory.',
      'metaLeft': 'Theory (L-T-P: 4-0-0)',
      'metaRight': '25 Internal + 75 External',
      'pdfUrl': unpgSem6MathSyllabusPdf,
      'pdfLabel': 'Math 6th Sem Syllabus (PDF · 466 KB)',
      'pdfFilename': 'Math_6th_Sem_Syllabus.pdf',
      'parts': [
        {
          'label': 'Part A — Numerical Analysis',
          'items': [
            'Unit I: Errors, finite differences & operators, Newton’s forward/backward, divided difference, and Lagrange interpolation.',
            'Unit II: Bisection, Regula-Falsi, Newton–Raphson, Iteration; Gauss elimination, Gauss–Jordan, LU decomposition & Gauss–Seidel.',
            'Unit III: Numerical differentiation; Trapezoidal, Simpson’s 1/3 & 3/8, and Weddle’s quadrature rules.',
            'Unit IV: ODE numerical solutions: Picard, Taylor series, Euler, Modified Euler & Runge–Kutta methods.',
          ],
        },
        {
          'label': 'Part B — Operations Research',
          'items': [
            'Unit V: Mathematical modeling, convex sets & functions, LPP graphical & analytical solutions, canonical & standard forms.',
            'Unit VI: Simplex, Big-M, Two-Phase methods, duality theory & Dual Simplex method.',
            'Unit VII: Transportation problem (IBFS, MODI optimality, degeneracy, maximization) & Assignment problem (Hungarian method).',
            'Unit VIII: Game Theory: two-person zero-sum games, minimax–maximin, saddle points, dominance rules & graphical 2×n / m×2 solutions.',
          ],
        },
      ],
    },
    {
      'code': 'MAT 306F',
      'subject': 'Mathematics',
      'type': 'Practical · 2 Credits',
      'isPractical': true,
      'title': 'Practical (Computer Lab — Numerical Methods)',
      'description':
          'Hands-on numerical computation using SageMath, Mathematica, MATLAB, Maple, Scilab, R, Python, or C programming covering root-finding, linear systems, interpolation, quadrature, ODEs, and difference equations.',
      'metaLeft': 'Practical Lab (L-T-P: 0-0-4)',
      'metaRight': '25 Internal + 75 External',
      'pdfUrl': unpgSem6MathSyllabusPdf,
      'pdfLabel': 'Math 6th Sem Syllabus (PDF · 466 KB)',
      'pdfFilename': 'Math_6th_Sem_Syllabus.pdf',
      'parts': [
        {
          'label': 'Lab Experiments (1–8)',
          'items': [
            '1. Equations: Bisection, Regula-Falsi, Newton–Raphson & Iteration methods.',
            '2. Linear Systems: LU decomposition, Gaussian elimination & Gauss–Seidel.',
            '3. Interpolation: Newton’s forward/backward, Lagrange & divided difference.',
            '4–5. Integration: Trapezoidal, Simpson’s 1/3, Simpson’s 3/8 & Weddle’s rules.',
            '6. ODEs: Euler & Runge–Kutta methods.',
            '7–8. Difference Equations: Picard method & Taylor series method.',
          ],
        },
      ],
    },
    {
      'code': 'PHY 304F',
      'subject': 'Physics',
      'type': 'Theory · 4 Credits',
      'isPractical': false,
      'title': 'Solid State Physics & Nuclear Physics',
      'description':
          'Crystal structures, X-ray diffraction, reciprocal lattice, crystal bonding, lattice vibrations & band theory, alongside nuclear properties, decays, models, reactions, accelerators, detectors & elementary particles.',
      'metaLeft': 'Theory (Credits: 4+0)',
      'metaRight': 'DDUGU Core',
      'pdfUrl': unpgSem6PhysicsSyllabusPdf,
      'pdfLabel': 'Physics 6th Sem Syllabus (PDF · 281 KB)',
      'pdfFilename': 'Physics_6th_Sem_Syllabus.pdf',
      'parts': [
        {
          'label': 'Part A — Solid State Physics',
          'items': [
            'Unit 1 (Crystal Structure): Lattice & basis, symmetry, point/space groups, 2D/3D Bravais lattices, Miller indices, HCP, FCC, Diamond, ZnS, NaCl, CsCl.',
            'Unit 2 (Crystal Diffraction): Bragg’s law, Laue/Rotating crystal/Powder methods, reciprocal lattice, Ewald’s method & Brillouin zones.',
            'Unit 3 (Crystal Bindings): Ionic, covalent, metallic, van der Waals & hydrogen bonds; cohesive energy & Madelung constant.',
            'Unit 4 (Lattice Vibrations & Band Theory): Mono/diatomic chains, phonons, Dulong–Petit & Einstein heat capacity, Fermi energy, Hall effect, Bloch theorem & Kronig–Penney model.',
          ],
        },
        {
          'label': 'Part B — Nuclear Physics',
          'items': [
            'Unit 1 (Nuclear Forces & Decays): Mass, binding energy, magnetic dipole/electric quadrupole moments, deuteron, alpha/beta/gamma decay & radioactive series.',
            'Unit 2 (Models & Reactions): Liquid drop & Bethe–Weizsäcker formula, single particle shell model, nuclear fission/fusion & reactors.',
            'Unit 3 (Accelerators & Detectors): Van de Graaff, Cyclotron, Synchrotron; GM counter, semiconductor, scintillation & Wilson cloud chamber.',
            'Unit 4 (Elementary Particles): Fundamental interactions, mediating quanta, antiparticles & particle classification.',
          ],
        },
      ],
    },
    {
      'code': 'PHY 305F',
      'subject': 'Physics',
      'type': 'Theory · 4 Credits',
      'isPractical': false,
      'title': 'Analog & Digital — Principles & Applications',
      'description':
          'Semiconductor junctions, two-port transistor modeling, JFET & MOSFET devices, followed by number systems, binary arithmetic, logic gates, Boolean algebra, K-maps, and combinational & sequential circuits.',
      'metaLeft': 'Theory (Credits: 4+0)',
      'metaRight': 'DDUGU Core',
      'pdfUrl': unpgSem6PhysicsSyllabusPdf,
      'pdfLabel': 'Physics 6th Sem Syllabus (PDF · 281 KB)',
      'pdfFilename': 'Physics_6th_Sem_Syllabus.pdf',
      'parts': [
        {
          'label': 'Part A — Analog Electronics',
          'items': [
            'Unit 1 (Semiconductor Junction): Fermi energy, carrier densities, drift/diffusion, work function, barrier potential/width, capacitance, diode equation & dynamic resistance.',
            'Unit 2 (Transistor Modeling): Two-port Z, Y & h-parameters for CB/CE/CC; hybrid model impedance & gain analysis.',
            'Unit 3 (JFET): N/P-channel construction, CS/CD/CG configs, Shockley equation, characteristics, biasing & BJT vs JFET comparison.',
            'Unit 4 (MOSFET): DE-MOSFET & E-MOSFET construction, working, drain/transfer characteristics & JFET vs MOSFET comparison.',
          ],
        },
        {
          'label': 'Part B — Digital Electronics',
          'items': [
            'Unit 1 (Number System): Binary, Octal, Decimal, Hexadecimal; BCD, Excess-3, Parity, Gray, ASCII & EBCDIC codes.',
            'Unit 2 (Binary Arithmetic): Addition, 9’s/10’s & 1’s/2’s complement subtraction, multiplication & division.',
            'Unit 3 (Logic Gates): OR/AND/NOT/NOR/NAND/EX-OR/EX-NOR, De Morgan’s theorems, universal gates, Boolean algebra & K-maps.',
            'Unit 4 (Combinational & Sequential): Half/full adders & subtractors, MUX/DEMUX, decoders/encoders, SR/JK/D flip-flops, shift registers & counters.',
          ],
        },
      ],
    },
    {
      'code': 'PHY 306F',
      'subject': 'Physics',
      'type': 'Practical · 2 Credits',
      'isPractical': true,
      'title': 'Practical (Analog & Digital Circuits)',
      'description':
          'Hands-on analog and digital electronics lab covering Richardson–Dushman equation, FET & MOSFET characteristics, basic logic gates, and TTL IC verification experiments.',
      'metaLeft': 'Practical Lab (Credits: 0+2)',
      'metaRight': '10 Experiments',
      'pdfUrl': unpgSem6PhysicsSyllabusPdf,
      'pdfLabel': 'Physics 6th Sem Syllabus (PDF · 281 KB)',
      'pdfFilename': 'Physics_6th_Sem_Syllabus.pdf',
      'parts': [
        {
          'label': 'Lab Experiment List (1–10)',
          'items': [
            '1. Verification of Richardson–Dushman equation & cathode work function.',
            '2. Characteristics & parameters of a Field Effect Transistor (FET).',
            '3. Characteristics of MOSFET.',
            '4. Verification of truth table of OR, AND & NOT gates.',
            '5–6. AND gate (TTL IC 7408) & OR gate (TTL IC 7432).',
            '7–8. NAND gate (TTL IC 7400) & NOR gate (TTL IC 7402) as Universal gates.',
            '9–10. NOT gate (TTL IC 7404) & Ex-OR gate (TTL IC 7486).',
          ],
        },
      ],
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
