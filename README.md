# Vaibhav Geometer — Android App

Native Flutter Android companion app for [vaibhavgeometer.github.io](https://vaibhavgeometer.github.io/), bringing the full academic & portfolio ecosystem to Android with offline-first datasets, live Cloud Sync v3.0, and a clean dark/AMOLED Material 3 architecture inspired by [lichess-org/mobile](https://github.com/lichess-org/mobile).

## Features

- **Home Dashboard & Portfolio**
  - Vaibhav Priyadarshi profile hero with quick actions
  - Live **IIT JAM 2027** countdown timer (`14 Feb 2027, 09:30 AM IST`)
  - At-a-glance JAM & UNPG solved progress, daily count, and study streak cards
  - Digital Art Gallery preview strip & featured GitHub repositories
- **IIT JAM Mathematics (MA) Portal**
  - All **58 Mock Tests** (22 Year Papers 2005–2026 + 27 Era Subtopic Tests + 9 Full-Archive Tests)
  - **Official CBT Simulator** (MCQ / MSQ / NAT, negative marking, exact `0.001` NAT tolerance with range/`or` parsing, MTA handling, timer, Question Palette, Mark for Review, built-in Scientific Calculator, pinch-to-zoom official screenshots) + **Practice Mode**
  - **885-PYQ Tracker** (search, status/topic/difficulty filters, Out-of-Syllabus toggle, 5-tier difficulty tagging)
  - **Custom Mixed Mock Builder** (launch directly in CBT or generate & share a custom PDF)
  - **22-Year Analytics & Study Velocity** (`fl_chart` 7-day activity chart, domain weightage pie chart, top subtopics, completion ETA)
  - **Resources** (Syllabus, 22-Year Original PYQs, 10-page Analytics Report, 14 Answer Keys, all 59 Mock Test & OOS PDFs with offline caching)
- **UNPG B.Sc. Mathematics & Physics Portal**
  - All **15 Official Papers (750 MCQs)** across `MAT301F`, `MAT302F`, `MAT303F`, `PHY301F`, `PHY302F` (2023–2026)
  - Official 90-minute CBT & Practice simulator with explanations and **16 YouTube Video Solutions**
  - **750-PYQ Tracker**, **Custom Mixed Mock Builder & PDF Export**, and **5th Sem Exam Timetable** with live countdowns
  - **Semesters I–IV Cohort Results** (70 students instant search, detailed marksheet bottom sheet, CGPA rankings, Semester & 42 Course Toppers, `fl_chart` grade distribution charts, PDF links)
- **Unified Cloud Sync (v3.0)**
  - Byte-compatible with `https://jam-cloud-sync.vaibhav27182.workers.dev/api/sync`
  - `VP-XXXX-XXXX` pass codes with SHA-256 protected write tokens (`CODE.TOKEN`)
  - Optimistic concurrency (`If-Match` / `409 Conflict` auto-merge retry), read-only protection, and QR code sharing
- **Digital Art Gallery**
  - All 4 original artworks bundled locally with a swipeable pinch-to-zoom lightbox
- **Tools & Settings**
  - Full recursive-descent **Scientific Calculator** (DEG/RAD, trig, inverse trig, hyperbolic, log/ln, roots, factorial, memory, history)
  - **CUET-PG Mathematics Archive** (2024, 2025, 2026 PDFs)
  - Contact & Links (one-click email copy, Linktree, GitHub, Vaibhav Games)
  - **System / Dark / AMOLED Black / Light** themes inspired by `lichess-org/mobile`, haptics toggle, daily pace target, and offline PDF cache manager

## Architecture (Inspired by `lichess-org/mobile`)

```text
lib/
├── main.dart                     # Bootstrap & Riverpod ProviderScope
└── src/
    ├── app.dart                  # Root MaterialApp & theme wiring
    ├── constants.dart            # Endpoints, schedules, repos, artworks, keys
    ├── tab_scaffold.dart         # Persistent 5-tab NavigationBar shell
    ├── styles/                   # AppColors, Light/Dark/AMOLED themes, Styles
    ├── utils/                    # External URL helper
    ├── model/                    # Pure domain models & Riverpod 3 Notifiers
    │   ├── cbt/                  # Shared CBT models & exact evaluator
    │   ├── jam/                  # JAM dataset loader & tracker state
    │   ├── unpg/                 # UNPG papers, tracker & Sem I–IV results
    │   ├── sync/                 # Unified Cloud Sync v3.0 engine
    │   ├── calculator/           # Pure-Dart scientific expression parser
    │   ├── pdf/                  # Offline PDF cache & custom PDF generator
    │   └── settings/             # Theme, haptics & study pace settings
    ├── widgets/                  # Shared cards, badges, countdown, image viewer
    └── view/                     # Feature screens (Home, JAM, UNPG, CBT, Gallery, Tools, Sync, Contact, Settings)
```

## Building from Source

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

## License

Released under the [MIT License](LICENSE). Exam content belongs to the respective examination bodies (IIT JAM, UNPG / DDUGU, NTA CUET-PG).
