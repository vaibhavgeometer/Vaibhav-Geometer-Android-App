import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaibhav_geometer_app/src/constants.dart';
import 'package:vaibhav_geometer_app/src/model/cbt/cbt_models.dart';
import 'package:vaibhav_geometer_app/src/model/jam/jam_models.dart';
import 'package:vaibhav_geometer_app/src/model/jam/jam_providers.dart';
import 'package:vaibhav_geometer_app/src/model/offline/offline_resource_service.dart';
import 'package:vaibhav_geometer_app/src/model/pdf/pdf_service.dart';
import 'package:vaibhav_geometer_app/src/model/settings/app_settings.dart';
import 'package:vaibhav_geometer_app/src/styles/app_colors.dart';
import 'package:vaibhav_geometer_app/src/utils/url_helper.dart';
import 'package:vaibhav_geometer_app/src/view/cbt/cbt_simulator_screen.dart';
import 'package:vaibhav_geometer_app/src/view/sync/sync_screen.dart';
import 'package:vaibhav_geometer_app/src/widgets/common_widgets.dart';
import 'package:vaibhav_geometer_app/src/widgets/question_image_viewer.dart';

class JamPortalScreen extends ConsumerWidget {
  const JamPortalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncData = ref.watch(jamDatasetProvider);
    final tracker = ref.watch(jamTrackerProvider);

    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('IIT JAM Mathematics', overflow: TextOverflow.ellipsis),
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
              Tab(text: 'Tests (58)'),
              Tab(text: 'PYQ Tracker'),
              Tab(text: 'Custom Mock'),
              Tab(text: 'Analytics'),
              Tab(text: 'Resources'),
            ],
          ),
        ),
        body: switch (asyncData) {
          AsyncLoading() => const Center(child: CircularProgressIndicator()),
          AsyncError(:final error) => Center(child: Text('Failed to load JAM data: $error')),
          AsyncData(value: final data) => TabBarView(
            children: [
              _JamTestsTab(data: data, tracker: tracker),
              _JamTrackerTab(data: data, tracker: tracker),
              _JamCustomBuilderTab(data: data),
              _JamAnalyticsTab(data: data, tracker: tracker),
              _JamResourcesTab(data: data),
            ],
          ),
        },
      ),
    );
  }
}

class _JamTestsTab extends StatefulWidget {
  const _JamTestsTab({required this.data, required this.tracker});
  final JamDataset data;
  final JamTrackerState tracker;

  @override
  State<_JamTestsTab> createState() => _JamTestsTabState();
}

class _JamTestsTabState extends State<_JamTestsTab> {
  String _section = 'year';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final list = switch (_section) {
      'subtopic' => widget.data.eraSubtopicTests,
      'archive' => widget.data.archiveTopicTests,
      _ => widget.data.yearTests,
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        // Progress overview banner
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.insights_outlined, color: AppColors.cyan, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      '${widget.tracker.solvedCount} / ${widget.data.pyqs.length} PYQs Solved',
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5),
                    ),
                    const Spacer(),
                    Text(
                      '${((widget.tracker.solvedCount / max(1, widget.data.pyqs.length)) * 100).toStringAsFixed(1)}%',
                      style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.cyan),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: LinearProgressIndicator(
                    value: widget.tracker.solvedCount / max(1, widget.data.pyqs.length),
                    minHeight: 7,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Today: ${widget.tracker.solvedTodayCount} solved  •  Streak: ${widget.tracker.currentStreakDays}d  •  Scores recorded: ${widget.tracker.scores.length}',
                  style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                label: Text('22 Year Papers (${widget.data.yearTests.length})'),
                selected: _section == 'year',
                onSelected: (_) => setState(() => _section = 'year'),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: Text('Era Subtopics (${widget.data.eraSubtopicTests.length})'),
                selected: _section == 'subtopic',
                onSelected: (_) => setState(() => _section = 'subtopic'),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: Text('Full Archive (${widget.data.archiveTopicTests.length})'),
                selected: _section == 'archive',
                onSelected: (_) => setState(() => _section = 'archive'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (final t in list) ...[
          _MockTestCard(test: t, savedScore: widget.tracker.scores[t.id]),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _MockTestCard extends StatelessWidget {
  const _MockTestCard({required this.test, this.savedScore});
  final MockTest test;
  final String? savedScore;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    test.name,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                  ),
                ),
                if (savedScore != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      savedScore!,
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
              '${test.category} • ${test.totalQuestions} Qs • ${test.totalMarks.toStringAsFixed(0)} Marks • ${test.durationMinutes} min',
              style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => CbtSimulatorScreen(test: test, mode: CbtMode.official),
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
                        builder: (_) => CbtSimulatorScreen(test: test, mode: CbtMode.practice),
                      ),
                    ),
                    icon: const Icon(Icons.menu_book_outlined, size: 17),
                    label: const Text('Practice'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _JamTrackerTab extends ConsumerStatefulWidget {
  const _JamTrackerTab({required this.data, required this.tracker});
  final JamDataset data;
  final JamTrackerState tracker;

  @override
  ConsumerState<_JamTrackerTab> createState() => _JamTrackerTabState();
}

class _JamTrackerTabState extends ConsumerState<_JamTrackerTab> {
  String _search = '';
  String _statusFilter = 'all';
  String _topicFilter = 'All';
  String _diffFilter = 'all';
  bool _hideOos = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final topics = ['All', ...widget.data.topics];

    final filtered =
        widget.data.pyqs.where((p) {
          if (_hideOos && p.isOutOfSyllabus) return false;
          final entry = widget.tracker.questions[p.id];
          final solved = entry?.solved ?? false;
          final diff = entry?.difficulty ?? 'unrated';

          if (_statusFilter == 'solved' && !solved) return false;
          if (_statusFilter == 'unsolved' && solved) return false;
          if (_topicFilter != 'All' && p.topic != _topicFilter) return false;
          if (_diffFilter != 'all' && diff != _diffFilter) return false;

          if (_search.trim().isNotEmpty) {
            final q = _search.toLowerCase().trim();
            final hay = '${p.id} ${p.year} q${p.questionNumber} ${p.topic} ${p.subTopic}'
                .toLowerCase();
            if (!hay.contains(q)) return false;
          }
          return true;
        }).toList()..sort((a, b) {
          final c = b.year.compareTo(a.year);
          return c != 0 ? c : a.questionNumber.compareTo(b.questionNumber);
        });

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: Column(
            children: [
              TextField(
                decoration: const InputDecoration(
                  hintText: 'Search 885 PYQs (e.g. 2025 Q12, Groups, Series)...',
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
                          selected: _statusFilter == s.$1,
                          onSelected: (_) => setState(() => _statusFilter = s.$1),
                        ),
                      ),
                    FilterChip(
                      label: const Text('Hide OOS'),
                      selected: _hideOos,
                      onSelected: (v) => setState(() => _hideOos = v),
                    ),
                    const SizedBox(width: 6),
                    DropdownButtonHideUnderline(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: cs.outline),
                        ),
                        child: DropdownButton<String>(
                          value: _topicFilter,
                          isDense: true,
                          items: [
                            for (final t in topics)
                              DropdownMenuItem(
                                value: t,
                                child: Text(t, style: const TextStyle(fontSize: 12.5)),
                              ),
                          ],
                          onChanged: (v) => setState(() => _topicFilter = v ?? 'All'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    DropdownButtonHideUnderline(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: cs.outline),
                        ),
                        child: DropdownButton<String>(
                          value: _diffFilter,
                          isDense: true,
                          items: [
                            const DropdownMenuItem(
                              value: 'all',
                              child: Text('Any Diff', style: TextStyle(fontSize: 12.5)),
                            ),
                            for (final id in [...AppConstants.difficultyIds, 'unrated'])
                              DropdownMenuItem(
                                value: id,
                                child: Text(
                                  AppColors.difficultyLabel(id),
                                  style: const TextStyle(fontSize: 12.5),
                                ),
                              ),
                          ],
                          onChanged: (v) => setState(() => _diffFilter = v ?? 'all'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Text(
                    'Showing ${filtered.length} questions',
                    style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: () => ref
                        .read(jamTrackerProvider.notifier)
                        .setOosMarkedUnnecessary(!widget.tracker.oosMarkedUnnecessary),
                    child: Text(
                      widget.tracker.oosMarkedUnnecessary
                          ? 'OOS Marked Optional ✓'
                          : 'Mark OOS Optional',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.cyan,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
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
              final p = filtered[idx];
              final entry = widget.tracker.questions[p.id];
              final solved = entry?.solved ?? false;
              final qObj = widget.data.allQuestionsById[p.id];

              return Card(
                child: ListTile(
                  leading: IconButton(
                    icon: Icon(
                      solved ? Icons.check_circle : Icons.radio_button_unchecked,
                      color: solved ? AppColors.success : cs.onSurfaceVariant,
                    ),
                    onPressed: () => ref.read(jamTrackerProvider.notifier).toggleSolved(p.id),
                  ),
                  title: Text(
                    'JAM ${p.year} • Q${p.questionNumber}',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                  ),
                  subtitle: Text(
                    '${p.topic} › ${p.subTopic}\nKey: ${p.answer}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                  ),
                  isThreeLine: true,
                  trailing: DifficultyBadge(
                    difficultyId: entry?.difficulty,
                    compact: true,
                    onTap: () => showDifficultyPicker(
                      context,
                      title: 'Rate ${p.id}',
                      current: entry?.difficulty,
                      onSelected: (level) =>
                          ref.read(jamTrackerProvider.notifier).setDifficulty(p.id, level),
                    ),
                  ),
                  onTap: () {
                    final imgUrl =
                        qObj?.imageUrl ??
                        '${AppConstants.jamBaseUrl}/assets/PYQs_Screenshots/${p.year}/JAM_${p.year}_Q${p.questionNumber}.png';
                    showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      showDragHandle: true,
                      builder: (ctx) => SafeArea(
                        top: false,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'JAM ${p.year} • Q${p.questionNumber} (${p.topic})',
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                p.subTopic,
                                style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
                              ),
                              const SizedBox(height: 10),
                              QuestionImageCard(
                                imageUrl: imgUrl,
                                title: 'JAM ${p.year} Q${p.questionNumber}',
                                maxHeight: 340,
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Official Key: ${p.answer}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.success,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                  FilledButton.icon(
                                    onPressed: () {
                                      ref.read(jamTrackerProvider.notifier).toggleSolved(p.id);
                                      Navigator.of(ctx).pop();
                                    },
                                    icon: Icon(solved ? Icons.undo : Icons.check, size: 17),
                                    label: Text(solved ? 'Mark Unsolved' : 'Mark Solved'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _JamCustomBuilderTab extends StatefulWidget {
  const _JamCustomBuilderTab({required this.data});
  final JamDataset data;

  @override
  State<_JamCustomBuilderTab> createState() => _JamCustomBuilderTabState();
}

class _JamCustomBuilderTabState extends State<_JamCustomBuilderTab> {
  final Set<String> _selectedTopics = {};
  final Set<String> _selectedTypes = {'MCQ', 'MSQ', 'NAT'};
  int _questionCount = 20;
  CbtMode _mode = CbtMode.practice;
  bool _shuffle = true;
  bool _exportingPdf = false;

  @override
  void initState() {
    super.initState();
    _selectedTopics.addAll(
      widget.data.topics.where((t) => !t.toLowerCase().contains('out of syllabus')),
    );
  }

  List<ExamQuestion> _buildPool() {
    final seen = <String>{};
    final pool = <ExamQuestion>[];
    for (final q in widget.data.allQuestionsById.values) {
      if (!seen.add(q.id)) continue;
      if (_selectedTopics.isNotEmpty && !_selectedTopics.contains(q.topic)) continue;
      if (!_selectedTypes.contains(q.type)) continue;
      pool.add(q);
    }
    if (_shuffle) {
      pool.shuffle(Random());
    }
    return pool.take(_questionCount.clamp(1, max(1, pool.length))).toList();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final matchingCount = widget.data.allQuestionsById.values
        .where(
          (q) =>
              (_selectedTopics.isEmpty || _selectedTopics.contains(q.topic)) &&
              _selectedTypes.contains(q.type),
        )
        .length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        const SectionHeader(
          title: 'Custom Mixed Mock Builder',
          subtitle: 'Combine any topics & question types for CBT or downloadable PDF',
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Select Topics', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final topic in widget.data.topics)
                      FilterChip(
                        label: Text(topic, style: const TextStyle(fontSize: 12)),
                        selected: _selectedTopics.contains(topic),
                        onSelected: (v) {
                          setState(() {
                            if (v) {
                              _selectedTopics.add(topic);
                            } else {
                              _selectedTopics.remove(topic);
                            }
                          });
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text('Question Types', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final tp in const ['MCQ', 'MSQ', 'NAT'])
                      FilterChip(
                        label: Text(tp),
                        selected: _selectedTypes.contains(tp),
                        onSelected: (v) {
                          setState(() {
                            if (v) {
                              _selectedTypes.add(tp);
                            } else if (_selectedTypes.length > 1) {
                              _selectedTypes.remove(tp);
                            }
                          });
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Text('Question Count:', style: TextStyle(fontWeight: FontWeight.w700)),
                    const Spacer(),
                    Text(
                      '$_questionCount (of $matchingCount matching)',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: cs.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                Slider(
                  min: 5,
                  max: 60,
                  divisions: 11,
                  value: _questionCount.toDouble(),
                  onChanged: (v) => setState(() => _questionCount = v.round()),
                ),
                Row(
                  children: [
                    ChoiceChip(
                      label: const Text('Practice Mode'),
                      selected: _mode == CbtMode.practice,
                      onSelected: (_) => setState(() => _mode = CbtMode.practice),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Official Timed'),
                      selected: _mode == CbtMode.official,
                      onSelected: (_) => setState(() => _mode = CbtMode.official),
                    ),
                  ],
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Shuffle Questions', style: TextStyle(fontSize: 13.5)),
                  value: _shuffle,
                  onChanged: (v) => setState(() => _shuffle = v),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: matchingCount == 0
              ? null
              : () {
                  final pool = _buildPool();
                  final totalMarks = pool.fold<double>(0, (s, q) => s + q.marks);
                  final test = MockTest(
                    id: 'JAM_CUSTOM_${DateTime.now().millisecondsSinceEpoch}',
                    portal: ExamPortal.jam,
                    name: 'Custom JAM Mock (${pool.length} Qs)',
                    category: 'Custom Builder',
                    pattern: 'Mixed ${_selectedTypes.join(" • ")}',
                    totalQuestions: pool.length,
                    totalMarks: totalMarks,
                    durationMinutes: max(15, pool.length * 3),
                    questions: pool,
                  );
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => CbtSimulatorScreen(test: test, mode: _mode),
                    ),
                  );
                },
          icon: const Icon(Icons.play_arrow_rounded),
          label: const Text('Start Custom CBT Session'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: matchingCount == 0 || _exportingPdf
              ? null
              : () async {
                  setState(() => _exportingPdf = true);
                  try {
                    final pool = _buildPool();
                    final file = await PdfService.generateCustomMockPdf(
                      title: 'IIT JAM MA — Custom Mock Test',
                      subtitle: 'Topics: ${_selectedTopics.join(', ')}',
                      questions: pool,
                    );
                    await PdfService.shareFile(file, subject: 'Custom IIT JAM Mock Test PDF');
                  } finally {
                    if (mounted) setState(() => _exportingPdf = false);
                  }
                },
          icon: _exportingPdf
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.picture_as_pdf_outlined),
          label: const Text('Generate & Share Custom PDF'),
        ),
      ],
    );
  }
}

class _JamAnalyticsTab extends ConsumerWidget {
  const _JamAnalyticsTab({required this.data, required this.tracker});
  final JamDataset data;
  final JamTrackerState tracker;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final settings = ref.watch(appSettingsProvider);
    final topicCounts = data.topicCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final subCounts = data.subTopicCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final weekData = tracker.solvedByLastNDays(7);
    final remaining = max(0, data.pyqs.length - tracker.solvedCount);
    final etaDays = (remaining / max(1, settings.targetDailyPace)).ceil();

    final palette = [
      AppColors.cyan,
      AppColors.indigo,
      AppColors.success,
      AppColors.warning,
      AppColors.purple,
      AppColors.danger,
      AppColors.info,
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        const SectionHeader(
          title: 'Study Velocity & Forecast',
          subtitle: 'Live progress computed from your tracker',
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: StatTile(
                label: 'Solved Today',
                value: '${tracker.solvedTodayCount}',
                icon: Icons.today_outlined,
                color: AppColors.cyan,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatTile(
                label: 'Study Streak',
                value: '${tracker.currentStreakDays}d',
                icon: Icons.local_fire_department_outlined,
                color: AppColors.warning,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: StatTile(
                label: 'Remaining PYQs',
                value: '$remaining',
                subtitle: '${tracker.solvedCount}/${data.pyqs.length} done',
                icon: Icons.pending_actions_outlined,
                color: AppColors.indigo,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatTile(
                label: 'Completion ETA',
                value: remaining == 0 ? 'Done!' : '${etaDays}d',
                subtitle: 'At ${settings.targetDailyPace} Q/day',
                icon: Icons.flag_outlined,
                color: AppColors.success,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Last 7 Days Solving Activity',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 160,
                  child: BarChart(
                    BarChartData(
                      borderData: FlBorderData(show: false),
                      gridData: const FlGridData(show: false),
                      titlesData: FlTitlesData(
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: true, reservedSize: 28),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (val, _) {
                              final keys = weekData.keys.toList();
                              final i = val.toInt();
                              if (i < 0 || i >= keys.length) return const SizedBox.shrink();
                              return Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  keys[i],
                                  style: TextStyle(fontSize: 10, color: cs.onSurfaceVariant),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      barGroups: [
                        for (var i = 0; i < weekData.length; i++)
                          BarChartGroupData(
                            x: i,
                            barRods: [
                              BarChartRodData(
                                toY: weekData.values.elementAt(i).toDouble(),
                                color: AppColors.cyan,
                                width: 16,
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(5)),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        const SectionHeader(
          title: '22-Year Domain Weightage (2005–2026)',
          subtitle: 'Empirical breakdown across all 885 official questions',
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                SizedBox(
                  height: 190,
                  child: PieChart(
                    PieChartData(
                      centerSpaceRadius: 36,
                      sectionsSpace: 2,
                      sections: [
                        for (var i = 0; i < topicCounts.length; i++)
                          PieChartSectionData(
                            value: topicCounts[i].value.toDouble(),
                            color: palette[i % palette.length],
                            title:
                                '${((topicCounts[i].value / max(1, data.pyqs.length)) * 100).toStringAsFixed(0)}%',
                            titleStyle: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                            radius: 52,
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < topicCounts.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: palette[i % palette.length],
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(topicCounts[i].key, style: const TextStyle(fontSize: 12.5)),
                        ),
                        Text(
                          '${topicCounts[i].value} Qs',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Top Subtopics by Frequency',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                for (final sub in subCounts.take(12)) ...[
                  Row(
                    children: [
                      Expanded(child: Text(sub.key, style: const TextStyle(fontSize: 12.5))),
                      Text(
                        '${sub.value}',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: sub.value / max(1, subCounts.first.value),
                      minHeight: 5,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const PdfActionTile(
          title: '10-Page Project Analytics Report PDF',
          subtitle: 'Complete 22-year statistics, charts & era matrices',
          url: AppConstants.jamAnalyticsReportPdf,
          filename: 'IIT_JAM_MA_Project_Statistics_and_Analytics_Report.pdf',
        ),
      ],
    );
  }
}

class _JamResourcesTab extends ConsumerWidget {
  const _JamResourcesTab({required this.data});
  final JamDataset data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final offline = ref.watch(offlineDownloadProvider);
    final offlineNotifier = ref.read(offlineDownloadProvider.notifier);
    final shotStats = offline.stats[OfflineCategory.jamScreenshots] ?? const OfflineCategoryStats();
    final pdfStats = offline.stats[OfflineCategory.jamPdfs] ?? const OfflineCategoryStats();
    final yearPdfs = data.pdfManifest.where((p) => p.isYearPaper).toList();
    final oosPdfs = data.pdfManifest.where((p) => p.isOutOfSyllabus).toList();
    final topicPdfs = data.pdfManifest.where((p) => !p.isYearPaper && !p.isOutOfSyllabus).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        LiveCountdownWidget(
          targetDate: AppConstants.jam2027ExamDate,
          title: 'IIT JAM 2027 Mathematics (MA)',
          subtitle: 'Sunday, 14 Feb 2027 • 09:30 AM – 12:30 PM IST',
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => openExternalUrl(context, AppConstants.jamCalendarUrl),
          icon: const Icon(Icons.event_available_outlined),
          label: const Text('Add JAM 2027 to Google Calendar'),
        ),
        const SizedBox(height: 16),
        const SectionHeader(
          title: 'Offline Study Pack',
          subtitle: 'Download on demand so the app stays under 100 MB',
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (offline.isDownloading) ...[
                  LinearProgressIndicator(value: offline.progress > 0 ? offline.progress : null),
                  const SizedBox(height: 8),
                  Text(
                    offline.lastMessage,
                    style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: offlineNotifier.cancelDownload,
                    icon: const Icon(Icons.stop_circle_outlined, size: 18),
                    label: const Text('Cancel Download'),
                  ),
                ] else ...[
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () =>
                              offlineNotifier.downloadCategory(OfflineCategory.jamScreenshots),
                          icon: Icon(
                            shotStats.isComplete
                                ? Icons.offline_pin
                                : Icons.collections_outlined,
                            size: 18,
                          ),
                          label: Text(
                            shotStats.total > 0
                                ? 'Screenshots (${shotStats.downloaded}/${shotStats.total})'
                                : 'All Screenshots',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () => offlineNotifier.downloadCategory(OfflineCategory.jamPdfs),
                    icon: Icon(
                      pdfStats.isComplete ? Icons.offline_pin : Icons.picture_as_pdf_outlined,
                      size: 18,
                    ),
                    label: Text(
                      pdfStats.total > 0
                          ? 'Download All JAM PDFs (${pdfStats.downloaded}/${pdfStats.total})'
                          : 'Download All JAM PDFs & Keys',
                    ),
                  ),
                  if (offline.lastMessage.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      offline.lastMessage,
                      style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const SectionHeader(title: 'Core Official PDFs'),
        const SizedBox(height: 8),
        const PdfActionTile(
          title: 'Official IIT JAM MA Syllabus',
          subtitle: 'Current syllabus specification PDF',
          url: AppConstants.jamSyllabusPdf,
          filename: 'JAM_Syllabus.pdf',
        ),
        const SizedBox(height: 8),
        const PdfActionTile(
          title: '22-Year Original PYQs (2005–2026)',
          subtitle: 'Complete original archive PDF',
          url: AppConstants.jamOriginalPyqsPdf,
          filename: 'MA2005-2026_Original_PYQs.pdf',
        ),
        const SizedBox(height: 8),
        const PdfActionTile(
          title: '22-Year Analytics & Statistics Report',
          subtitle: '10-page vector report PDF',
          url: AppConstants.jamAnalyticsReportPdf,
          filename: 'IIT_JAM_MA_Project_Statistics_and_Analytics_Report.pdf',
        ),
        const SizedBox(height: 16),
        SectionHeader(title: 'Official Answer Keys (${AppConstants.jamAnswerKeys.length})'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final k in AppConstants.jamAnswerKeys)
              ActionChip(
                avatar: const Icon(Icons.key_outlined, size: 16, color: AppColors.warning),
                label: Text(k['label']!, style: const TextStyle(fontSize: 12)),
                onPressed: () => PdfService.openRemoteOrCached(
                  context: context,
                  url: '${AppConstants.jamBaseUrl}/assets/PYQs_Answer%20Keys/${k['file']}',
                  filename: k['file']!,
                  title: k['label']!,
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        SectionHeader(title: 'Year Mock Test PDFs (${yearPdfs.length})'),
        const SizedBox(height: 8),
        for (final p in yearPdfs) ...[
          PdfActionTile(
            title: p.name,
            subtitle: '${p.questions} Qs • ${p.pages} pages • ${p.sizeMb} MB',
            url: p.url,
            filename: p.filename,
          ),
          const SizedBox(height: 6),
        ],
        const SizedBox(height: 14),
        SectionHeader(title: 'Topic & Era PDFs (${topicPdfs.length})'),
        const SizedBox(height: 8),
        for (final p in topicPdfs) ...[
          PdfActionTile(
            title: p.name,
            subtitle: '${p.questions} Qs • ${p.pages} pages • ${p.sizeMb} MB',
            url: p.url,
            filename: p.filename,
          ),
          const SizedBox(height: 6),
        ],
        const SizedBox(height: 14),
        SectionHeader(title: 'Out-of-Syllabus Archives (${oosPdfs.length})'),
        const SizedBox(height: 8),
        for (final p in oosPdfs) ...[
          PdfActionTile(
            title: p.name,
            subtitle: '${p.questions} Qs • ${p.pages} pages • ${p.sizeMb} MB',
            url: p.url,
            filename: p.filename,
          ),
          const SizedBox(height: 6),
        ],
      ],
    );
  }
}
