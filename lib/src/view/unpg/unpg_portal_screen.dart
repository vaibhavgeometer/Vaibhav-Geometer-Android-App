import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaibhav_geometer_app/src/constants.dart';
import 'package:vaibhav_geometer_app/src/model/cbt/cbt_models.dart';
import 'package:vaibhav_geometer_app/src/model/pdf/pdf_service.dart';
import 'package:vaibhav_geometer_app/src/model/unpg/unpg_models.dart';
import 'package:vaibhav_geometer_app/src/model/unpg/unpg_providers.dart';
import 'package:vaibhav_geometer_app/src/styles/app_colors.dart';
import 'package:vaibhav_geometer_app/src/utils/url_helper.dart';
import 'package:vaibhav_geometer_app/src/view/cbt/cbt_simulator_screen.dart';
import 'package:vaibhav_geometer_app/src/view/sync/sync_screen.dart';
import 'package:vaibhav_geometer_app/src/view/unpg/unpg_results_tab.dart';
import 'package:vaibhav_geometer_app/src/widgets/common_widgets.dart';
import 'package:vaibhav_geometer_app/src/widgets/question_image_viewer.dart';

class UnpgPortalScreen extends ConsumerWidget {
  const UnpgPortalScreen({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncData = ref.watch(unpgDatasetProvider);
    final tracker = ref.watch(unpgTrackerProvider);

    return DefaultTabController(
      length: 6,
      initialIndex: initialTab.clamp(0, 5),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('UNPG BSc Math & Physics', overflow: TextOverflow.ellipsis),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: SyncStatusPill(
                onTap: () =>
                    Navigator.of(context)
                        .push(MaterialPageRoute<void>(builder: (_) => const SyncScreen())),
              ),
            ),
          ],
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: 'Sem VI (Active)'),
              Tab(text: 'Sem V Archive (15)'),
              Tab(text: 'Sem V Tracker'),
              Tab(text: 'Results (I–IV)'),
              Tab(text: 'Videos & Custom'),
              Tab(text: 'PDFs & Schedule'),
            ],
          ),
        ),
        body: switch (asyncData) {
          AsyncLoading() => const Center(child: CircularProgressIndicator()),
          AsyncError(:final error) => Center(child: Text('Failed to load UNPG data: $error')),
          AsyncData(value: final data) => TabBarView(
            children: [
              _UnpgSem6Tab(tracker: tracker),
              _UnpgTestsTab(data: data, tracker: tracker),
              _UnpgTrackerTab(data: data, tracker: tracker),
              const UnpgResultsTab(),
              _UnpgVideosAndCustomTab(data: data),
              _UnpgPdfsAndScheduleTab(data: data),
            ],
          ),
        },
      ),
    );
  }
}

class _UnpgSem6Tab extends StatelessWidget {
  const _UnpgSem6Tab({required this.tracker});
  final UnpgTrackerState tracker;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final mathCourses =
        AppConstants.unpgSem6Courses.where((c) => c['subject'] == 'Mathematics').toList();
    final physicsCourses =
        AppConstants.unpgSem6Courses.where((c) => c['subject'] == 'Physics').toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        // Active Semester VI Banner
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.success.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.success.withValues(alpha: 0.38)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.bolt_rounded, color: AppColors.success, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Current Session: Semester VI Active (2026–2027)',
                      style: TextStyle(
                        color: AppColors.success,
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'UNPG Padrauna / DDUGU • NEP 2020 • 6 Courses (4 Theory + 2 Practical) • 20 Credits',
                      style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 8-Semester Roadmap Strip
        SizedBox(
          height: 58,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final sem in const [
                ('Sem I', 'Completed', AppColors.cyan),
                ('Sem II', 'Completed', AppColors.cyan),
                ('Sem III', 'Completed', AppColors.cyan),
                ('Sem IV', 'Completed', AppColors.cyan),
                ('Sem V', 'Archived', AppColors.warning),
                ('Sem VI', 'Ongoing', AppColors.success),
                ('Sem VII', 'Upcoming', AppColors.indigo),
                ('Sem VIII', 'Upcoming', AppColors.indigo),
              ]) ...[
                Container(
                  width: 84,
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                  decoration: BoxDecoration(
                    color: sem.$1 == 'Sem VI'
                        ? AppColors.success.withValues(alpha: 0.14)
                        : sem.$1 == 'Sem V'
                        ? AppColors.warning.withValues(alpha: 0.10)
                        : cs.surfaceContainerHighest.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: sem.$1 == 'Sem VI'
                          ? AppColors.success.withValues(alpha: 0.55)
                          : sem.$1 == 'Sem V'
                          ? AppColors.warning.withValues(alpha: 0.4)
                          : cs.outlineVariant.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        sem.$1,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                          color: (sem.$1 == 'Sem VI' || sem.$1 == 'Sem V') ? sem.$3 : null,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        sem.$2,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: sem.$3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        const SectionHeader(
          title: 'Mathematics Core Courses (10 Credits)',
          subtitle: 'MAT 304F – MAT 306F • 25 Internal + 75 External',
        ),
        const SizedBox(height: 8),
        for (final course in mathCourses) ...[
          _Sem6CourseCard(course: course),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 8),

        const SectionHeader(
          title: 'Physics Core Courses & Lab (10 Credits)',
          subtitle: 'PHY 304F – PHY 306F • DDUGU Core',
        ),
        const SizedBox(height: 8),
        for (final course in physicsCourses) ...[
          _Sem6CourseCard(course: course),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 10),

        const SectionHeader(
          title: 'Semester VI Official Syllabi',
          subtitle: '2 Official DDUGU Syllabus PDFs Available',
        ),
        const SizedBox(height: 8),
        const PdfActionTile(
          title: 'Mathematics 6th Sem Official Syllabus',
          subtitle: 'MAT 304F, MAT 305F & MAT 306F • 466 KB',
          url: AppConstants.unpgSem6MathSyllabusPdf,
          filename: 'Math_6th_Sem_Syllabus.pdf',
        ),
        const SizedBox(height: 8),
        const PdfActionTile(
          title: 'Physics 6th Sem Official Syllabus',
          subtitle: 'PHY 304F, PHY 305F & PHY 306F • 281 KB',
          url: AppConstants.unpgSem6PhysicsSyllabusPdf,
          filename: 'Physics_6th_Sem_Syllabus.pdf',
        ),
        const SizedBox(height: 16),

        // Archived Semester V Quick Access Card
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: AppColors.warning.withValues(alpha: 0.45)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.inventory_2_outlined, color: AppColors.warning, size: 20),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Archived: Semester V Exam & CBT Portal',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: AppColors.warning,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Completed Dec 2026. All 15 official papers (2023–2026), 90-min CBT mock tests, '
                  '750-question PYQ tracker (${tracker.solvedCount}/750 solved), 16 YouTube video solutions, '
                  'custom PDF builder, and the final exam timetable remain preserved.',
                  style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant, height: 1.4),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: () => DefaultTabController.of(context).animateTo(1),
                      icon: const Icon(Icons.timer_outlined, size: 16),
                      label: const Text('15 CBT Mocks'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => DefaultTabController.of(context).animateTo(2),
                      icon: const Icon(Icons.track_changes_outlined, size: 16),
                      label: const Text('PYQ Tracker'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => DefaultTabController.of(context).animateTo(4),
                      icon: const Icon(Icons.play_circle_outline, size: 16),
                      label: const Text('16 Videos'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => DefaultTabController.of(context).animateTo(5),
                      icon: const Icon(Icons.folder_outlined, size: 16),
                      label: const Text('PDFs & Schedule'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Sem6CourseCard extends StatelessWidget {
  const _Sem6CourseCard({required this.course});
  final Map<String, dynamic> course;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isPractical = course['isPractical'] == true;
    final badgeColor = isPractical ? AppColors.purple : AppColors.cyan;
    final parts = (course['parts'] as List<dynamic>).cast<Map<String, dynamic>>();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  course['code'] as String,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5,
                    color: cs.primary,
                    letterSpacing: 0.4,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: badgeColor.withValues(alpha: 0.35)),
                  ),
                  child: Text(
                    course['type'] as String,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: badgeColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              course['title'] as String,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
            ),
            const SizedBox(height: 4),
            Text(
              course['description'] as String,
              style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant, height: 1.4),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                Text(
                  course['metaLeft'] as String,
                  style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
                ),
                Text(
                  course['metaRight'] as String,
                  style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.only(bottom: 6),
                title: Text(
                  isPractical ? 'View Lab Experiments' : 'View Syllabus Units',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: cs.primary,
                  ),
                ),
                children: [
                  for (final part in parts) ...[
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 6, bottom: 4),
                        child: Text(
                          part['label'] as String,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                    for (final item in (part['items'] as List<dynamic>).cast<String>())
                      Padding(
                        padding: const EdgeInsets.only(left: 6, bottom: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                            Expanded(
                              child: Text(
                                item,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: cs.onSurfaceVariant,
                                  height: 1.38,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => PdfService.openRemoteOrCached(
                  context: context,
                  url: course['pdfUrl'] as String,
                  filename: course['pdfFilename'] as String,
                  title: course['pdfLabel'] as String,
                ),
                icon: const Icon(Icons.picture_as_pdf_outlined, size: 16),
                label: Text(
                  course['pdfLabel'] as String,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UnpgTestsTab extends StatefulWidget {
  const _UnpgTestsTab({required this.data, required this.tracker});
  final UnpgDataset data;
  final UnpgTrackerState tracker;

  @override
  State<_UnpgTestsTab> createState() => _UnpgTestsTabState();
}

class _UnpgTestsTabState extends State<_UnpgTestsTab> {
  String _course = 'All';
  String _year = 'All';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final filtered = widget.data.tests.where((t) {
      if (_course != 'All' && t.courseCode != _course) return false;
      if (_year != 'All' && t.yearLabel != _year) return false;
      return true;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.warning.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.warning.withValues(alpha: 0.38)),
          ),
          child: Row(
            children: [
              const Icon(Icons.inventory_2_outlined, color: AppColors.warning, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Archived Portal — Semester V completed Dec 2026. Semester VI is now active.',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => DefaultTabController.of(context).animateTo(0),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                child: const Text('Sem VI', style: TextStyle(fontSize: 11.5)),
              ),
            ],
          ),
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.school_outlined, color: AppColors.indigo, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      '${widget.tracker.solvedCount} / ${widget.data.allQuestions.length} Sem V PYQs Solved',
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                    ),
                    const Spacer(),
                    Text(
                      'Today: ${widget.tracker.solvedTodayCount}',
                      style: const TextStyle(
                        color: AppColors.indigo,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: LinearProgressIndicator(
                    value: widget.tracker.solvedCount / max(1, widget.data.allQuestions.length),
                    minHeight: 7,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final c in ['All', ...widget.data.courseCodes])
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(c, style: const TextStyle(fontSize: 12)),
                    selected: _course == c,
                    onSelected: (_) => setState(() => _course = c),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final y in ['All', ...widget.data.years])
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: FilterChip(
                    label: Text(y, style: const TextStyle(fontSize: 12)),
                    selected: _year == y,
                    onSelected: (_) => setState(() => _year = y),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        for (final t in filtered) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          t.name,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                        ),
                      ),
                      if (widget.tracker.scores[t.id] != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${widget.tracker.scores[t.id]!['score']}/${t.totalMarks.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppColors.success,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${t.subject} • ${t.totalQuestions} MCQs • ${t.totalMarks.toStringAsFixed(0)} Marks • ${t.durationMinutes} min',
                    style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => CbtSimulatorScreen(test: t, mode: CbtMode.official),
                            ),
                          ),
                          icon: const Icon(Icons.timer_outlined, size: 17),
                          label: const Text('Official CBT'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => CbtSimulatorScreen(test: t, mode: CbtMode.practice),
                            ),
                          ),
                          icon: const Icon(Icons.menu_book_outlined, size: 17),
                          label: const Text('Practice'),
                        ),
                      ),
                    ],
                  ),
                  if (t.videos.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        for (final v in t.videos)
                          ActionChip(
                            visualDensity: VisualDensity.compact,
                            avatar: const Icon(
                              Icons.play_circle_fill,
                              size: 15,
                              color: AppColors.danger,
                            ),
                            label: Text(v.title, style: const TextStyle(fontSize: 11)),
                            onPressed: () => openExternalUrl(context, v.url),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _UnpgTrackerTab extends ConsumerStatefulWidget {
  const _UnpgTrackerTab({required this.data, required this.tracker});
  final UnpgDataset data;
  final UnpgTrackerState tracker;

  @override
  ConsumerState<_UnpgTrackerTab> createState() => _UnpgTrackerTabState();
}

class _UnpgTrackerTabState extends ConsumerState<_UnpgTrackerTab> {
  String _search = '';
  String _course = 'All';
  String _status = 'all';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final filtered = widget.data.allQuestions.where((q) {
      if (_course != 'All' && q.courseCode != _course) return false;
      final solved = widget.tracker.solved.containsKey(q.id);
      if (_status == 'solved' && !solved) return false;
      if (_status == 'unsolved' && solved) return false;
      if (_search.trim().isNotEmpty) {
        final s = _search.toLowerCase().trim();
        final hay =
            '${q.id} ${q.courseCode} ${q.year} q${q.qNum} ${q.questionText} ${q.explanation}'
                .toLowerCase();
        if (!hay.contains(s)) return false;
      }
      return true;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: Column(
            children: [
              TextField(
                decoration: const InputDecoration(
                  hintText: 'Search 750 PYQs (e.g. MAT301F, Christoffel, Zeeman)...',
                  prefixIcon: Icon(Icons.search, size: 20),
                ),
                onChanged: (v) => setState(() => _search = v),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final s in const [
                      ('all', 'All'),
                      ('unsolved', 'Unsolved'),
                      ('solved', 'Solved'),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(s.$2),
                          selected: _status == s.$1,
                          onSelected: (_) => setState(() => _status = s.$1),
                        ),
                      ),
                    for (final c in ['All', ...widget.data.courseCodes])
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: FilterChip(
                          label: Text(c, style: const TextStyle(fontSize: 11.5)),
                          selected: _course == c,
                          onSelected: (_) => setState(() => _course = c),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Showing ${filtered.length} questions',
                  style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            itemCount: filtered.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (_, idx) {
              final q = filtered[idx];
              final solved = widget.tracker.solved.containsKey(q.id);
              final diff = widget.tracker.difficulty[q.id];
              return Card(
                child: ListTile(
                  leading: IconButton(
                    icon: Icon(
                      solved ? Icons.check_circle : Icons.radio_button_unchecked,
                      color: solved ? AppColors.success : cs.onSurfaceVariant,
                    ),
                    onPressed: () => ref.read(unpgTrackerProvider.notifier).toggleSolved(q.id),
                  ),
                  title: Text(
                    '${q.courseCode} • ${q.year} • Q${q.qNum}',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                  ),
                  subtitle: Text(
                    'Key: ${q.answerKey} • ${q.subTopic}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                  ),
                  trailing: DifficultyBadge(
                    difficultyId: diff,
                    compact: true,
                    onTap: () => showDifficultyPicker(
                      context,
                      title: 'Rate ${q.id}',
                      current: diff,
                      onSelected: (level) =>
                          ref.read(unpgTrackerProvider.notifier).setDifficulty(q.id, level),
                    ),
                  ),
                  onTap: () => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    showDragHandle: true,
                    builder: (ctx) => SafeArea(
                      top: false,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 22),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              '${q.courseCode} • ${q.year} • Q${q.qNum}',
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                            ),
                            const SizedBox(height: 10),
                            QuestionImageCard(
                              imageUrl: q.imageUrl,
                              title: '${q.courseCode} Q${q.qNum}',
                              fallbackText: q.questionText,
                              maxHeight: 300,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Official Key: ${q.answerKey}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppColors.success,
                              ),
                            ),
                            if (q.cleanExplanation.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                q.cleanExplanation,
                                style: const TextStyle(fontSize: 12.5, height: 1.45),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _UnpgVideosAndCustomTab extends StatefulWidget {
  const _UnpgVideosAndCustomTab({required this.data});
  final UnpgDataset data;

  @override
  State<_UnpgVideosAndCustomTab> createState() => _UnpgVideosAndCustomTabState();
}

class _UnpgVideosAndCustomTabState extends State<_UnpgVideosAndCustomTab> {
  final Set<String> _selectedCourses = {'MAT301F', 'MAT302F', 'MAT303F', 'PHY301F', 'PHY302F'};
  int _count = 25;
  bool _exporting = false;

  List<ExamQuestion> _pool() {
    final list =
        widget.data.allQuestions.where((q) => _selectedCourses.contains(q.courseCode)).toList()
          ..shuffle(Random());
    return list.take(_count.clamp(1, max(1, list.length))).toList();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        const SectionHeader(
          title: 'Custom Mixed Test Builder',
          subtitle: 'Mix MAT301F–PHY302F questions into a practice test or PDF',
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final c in widget.data.courseCodes)
                      FilterChip(
                        label: Text(c),
                        selected: _selectedCourses.contains(c),
                        onSelected: (v) {
                          setState(() {
                            if (v) {
                              _selectedCourses.add(c);
                            } else if (_selectedCourses.length > 1) {
                              _selectedCourses.remove(c);
                            }
                          });
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text('Questions: $_count', style: const TextStyle(fontWeight: FontWeight.w700)),
                Slider(
                  min: 10,
                  max: 75,
                  divisions: 13,
                  value: _count.toDouble(),
                  onChanged: (v) => setState(() => _count = v.round()),
                ),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          final pool = _pool();
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => CbtSimulatorScreen(
                                test: MockTest(
                                  id: 'UNPG_CUSTOM_${DateTime.now().millisecondsSinceEpoch}',
                                  portal: ExamPortal.unpg,
                                  name: 'Custom UNPG Mock (${pool.length} MCQs)',
                                  category: 'Custom Builder',
                                  pattern: '${pool.length} MCQs (+1.5 marks)',
                                  totalQuestions: pool.length,
                                  totalMarks: pool.length * 1.5,
                                  durationMinutes: max(20, (pool.length * 1.8).round()),
                                  questions: pool,
                                ),
                                mode: CbtMode.practice,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('Start Practice'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _exporting
                            ? null
                            : () async {
                                setState(() => _exporting = true);
                                try {
                                  final file = await PdfService.generateCustomMockPdf(
                                    title: 'UNPG Sem V — Custom Mock Paper',
                                    subtitle: 'Courses: ${_selectedCourses.join(', ')}',
                                    questions: _pool(),
                                  );
                                  await PdfService.shareFile(file, subject: 'Custom UNPG PDF');
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Failed to export PDF: $e')),
                                    );
                                  }
                                } finally {
                                  if (mounted) setState(() => _exporting = false);
                                }
                              },
                        icon: const Icon(Icons.picture_as_pdf_outlined, size: 17),
                        label: const Text('Export PDF'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        SectionHeader(
          title: 'YouTube Video Solutions (${widget.data.videos.length})',
          subtitle: 'Complete paper walkthroughs by course & year',
        ),
        const SizedBox(height: 8),
        for (final v in widget.data.videos) ...[
          Card(
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.danger.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.play_circle_fill, color: AppColors.danger),
              ),
              title: Text(
                '${v.courseCode} (${v.year}) — ${v.title}',
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
              ),
              subtitle: Text(
                v.url,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
              ),
              trailing: const Icon(Icons.open_in_new, size: 18),
              onTap: () => openExternalUrl(context, v.url),
            ),
          ),
          const SizedBox(height: 6),
        ],
      ],
    );
  }
}

class _UnpgPdfsAndScheduleTab extends StatefulWidget {
  const _UnpgPdfsAndScheduleTab({required this.data});
  final UnpgDataset data;

  @override
  State<_UnpgPdfsAndScheduleTab> createState() => _UnpgPdfsAndScheduleTabState();
}

class _UnpgPdfsAndScheduleTabState extends State<_UnpgPdfsAndScheduleTab> {
  bool _showTimetable = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        const SectionHeader(
          title: 'Semester VI Official Syllabi (Active)',
          subtitle: 'DDUGU NEP 2020 • Mathematics & Physics',
        ),
        const SizedBox(height: 8),
        const PdfActionTile(
          title: 'Mathematics 6th Sem Official Syllabus',
          subtitle: 'MAT 304F, MAT 305F & MAT 306F • 466 KB',
          url: AppConstants.unpgSem6MathSyllabusPdf,
          filename: 'Math_6th_Sem_Syllabus.pdf',
        ),
        const SizedBox(height: 8),
        const PdfActionTile(
          title: 'Physics 6th Sem Official Syllabus',
          subtitle: 'PHY 304F, PHY 305F & PHY 306F • 281 KB',
          url: AppConstants.unpgSem6PhysicsSyllabusPdf,
          filename: 'Physics_6th_Sem_Syllabus.pdf',
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.event_available_outlined, color: AppColors.warning, size: 18),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '5th Sem Exam Time Table (Completed)',
                            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                          ),
                          Text(
                            'Revised Notice 08 Dec 2026 • Completed Dec 2026',
                            style: TextStyle(fontSize: 11, color: AppColors.warning),
                          ),
                        ],
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => setState(() => _showTimetable = !_showTimetable),
                      icon: Icon(
                        _showTimetable ? Icons.expand_less : Icons.expand_more,
                        size: 18,
                      ),
                      label: Text(_showTimetable ? 'Hide' : 'Show'),
                    ),
                  ],
                ),
                if (_showTimetable) ...[
                  const SizedBox(height: 8),
                  for (final row in AppConstants.unpgTimetable) ...[
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${row['code']} — ${row['title']}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                '${row['dateLabel']} • ${row['timeLabel']}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: cs.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              LiveCountdownWidget(
                                targetDate: DateTime.parse(row['isoStart']!),
                                title: row['code']!,
                                compact: true,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            row['note']!,
                            style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const SectionHeader(title: 'Archived Semester V Syllabus & Paper PDFs'),
        const SizedBox(height: 8),
        const PdfActionTile(
          title: '5th Semester Official Syllabus',
          subtitle: 'CBCS / NEP 2020 official syllabus PDF (Archived)',
          url: AppConstants.unpgSyllabusPdf,
          filename: 'UNPG_5th_Sem_Syllabus.pdf',
        ),
        const SizedBox(height: 8),
        for (final p in widget.data.pdfManifest) ...[
          PdfActionTile(
            title: '${p.courseCode} (${p.year}) — ${p.courseTitle}',
            subtitle: '${p.totalQuestions} MCQs • ${p.sizeMb} MB',
            url: p.url,
            filename: p.pdfFile,
          ),
          const SizedBox(height: 6),
        ],
      ],
    );
  }
}
