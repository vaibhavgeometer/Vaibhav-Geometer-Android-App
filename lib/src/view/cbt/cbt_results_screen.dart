import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaibhav_geometer_app/src/constants.dart';
import 'package:vaibhav_geometer_app/src/model/cbt/cbt_models.dart';
import 'package:vaibhav_geometer_app/src/model/jam/jam_providers.dart';
import 'package:vaibhav_geometer_app/src/model/pdf/pdf_service.dart';
import 'package:vaibhav_geometer_app/src/model/unpg/unpg_providers.dart';
import 'package:vaibhav_geometer_app/src/styles/app_colors.dart';
import 'package:vaibhav_geometer_app/src/utils/url_helper.dart';
import 'package:vaibhav_geometer_app/src/view/cbt/cbt_simulator_screen.dart';
import 'package:vaibhav_geometer_app/src/widgets/common_widgets.dart';
import 'package:vaibhav_geometer_app/src/widgets/question_image_viewer.dart';

class CbtResultsScreen extends ConsumerStatefulWidget {
  const CbtResultsScreen({super.key, required this.result});

  final MockTestResult result;

  @override
  ConsumerState<CbtResultsScreen> createState() => _CbtResultsScreenState();
}

class _CbtResultsScreenState extends ConsumerState<CbtResultsScreen> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final res = widget.result;
    final isJam = res.test.portal == ExamPortal.jam;
    final jamTracker = isJam ? ref.watch(jamTrackerProvider) : null;
    final unpgTracker = !isJam ? ref.watch(unpgTrackerProvider) : null;

    final filtered = res.items.where((it) {
      if (_filter == 'correct') {
        return it.status == QuestionEvalStatus.correct || it.status == QuestionEvalStatus.mta;
      }
      if (_filter == 'incorrect') return it.status == QuestionEvalStatus.incorrect;
      if (_filter == 'unattempted') return it.status == QuestionEvalStatus.unattempted;
      return true;
    }).toList();

    final mins = res.timeSpentSeconds ~/ 60;
    final secs = res.timeSpentSeconds % 60;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Test Results & Analytics'),
        actions: [
          IconButton(
            tooltip: 'Retake Test',
            icon: const Icon(Icons.replay),
            onPressed: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) => CbtSimulatorScreen(test: res.test, mode: res.mode),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
        children: [
          // Score hero card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0E2A47), Color(0xFF1E1B4B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.cyan.withValues(alpha: 0.35)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  res.test.name,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      res.totalMarksEarned.toStringAsFixed(2),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6, left: 6),
                      child: Text(
                        '/ ${res.maxMarks.toStringAsFixed(0)} marks',
                        style: const TextStyle(
                          color: AppColors.cyan,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.cyan.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${res.percentage.toStringAsFixed(1)}%',
                        style: const TextStyle(color: AppColors.cyan, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: (res.percentage / 100).clamp(0.0, 1.0),
                    minHeight: 8,
                    backgroundColor: Colors.white12,
                    valueColor: const AlwaysStoppedAnimation(AppColors.cyan),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // 2x2 metrics grid
          Row(
            children: [
              Expanded(
                child: StatTile(
                  label: 'Correct',
                  value: '${res.correctCount}',
                  subtitle: '+${res.positiveMarks.toStringAsFixed(2)} marks',
                  icon: Icons.check_circle_outline,
                  color: AppColors.success,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatTile(
                  label: 'Incorrect',
                  value: '${res.incorrectCount}',
                  subtitle: '-${res.negativeMarks.toStringAsFixed(2)} penalty',
                  icon: Icons.cancel_outlined,
                  color: AppColors.danger,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: StatTile(
                  label: 'Accuracy',
                  value: '${res.accuracy.toStringAsFixed(1)}%',
                  subtitle: '${res.attemptedCount} attempted',
                  icon: Icons.track_changes_outlined,
                  color: AppColors.cyan,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatTile(
                  label: 'Time Spent',
                  value: '${mins}m ${secs}s',
                  subtitle: '${res.unattemptedCount} skipped',
                  icon: Icons.timer_outlined,
                  color: AppColors.warning,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Breakdown Pie Chart
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: SizedBox(
                height: 150,
                child: Row(
                  children: [
                    Expanded(
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: 30,
                          sections: [
                            if (res.correctCount > 0)
                              PieChartSectionData(
                                value: res.correctCount.toDouble(),
                                color: AppColors.success,
                                title: '${res.correctCount}',
                                titleStyle: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                                radius: 34,
                              ),
                            if (res.incorrectCount > 0)
                              PieChartSectionData(
                                value: res.incorrectCount.toDouble(),
                                color: AppColors.danger,
                                title: '${res.incorrectCount}',
                                titleStyle: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                                radius: 34,
                              ),
                            if (res.unattemptedCount > 0)
                              PieChartSectionData(
                                value: res.unattemptedCount.toDouble(),
                                color: AppColors.muted,
                                title: '${res.unattemptedCount}',
                                titleStyle: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                                radius: 34,
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ChartLegend(AppColors.success, 'Correct (${res.correctCount})'),
                        const SizedBox(height: 8),
                        _ChartLegend(AppColors.danger, 'Incorrect (${res.incorrectCount})'),
                        const SizedBox(height: 8),
                        _ChartLegend(AppColors.muted, 'Skipped (${res.unattemptedCount})'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          if (res.test.videos.isNotEmpty) ...[
            const SizedBox(height: 16),
            const SectionHeader(title: 'Video Solutions'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final v in res.test.videos)
                  ActionChip(
                    avatar: const Icon(Icons.play_circle_fill, color: AppColors.danger, size: 17),
                    label: Text(v.title),
                    onPressed: () => openExternalUrl(context, v.url),
                  ),
              ],
            ),
          ],

          const SizedBox(height: 18),
          const SectionHeader(title: 'Question-by-Question Review'),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final f in const [
                  ('all', 'All'),
                  ('correct', 'Correct'),
                  ('incorrect', 'Incorrect'),
                  ('unattempted', 'Skipped'),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(f.$2),
                      selected: _filter == f.$1,
                      onSelected: (_) => setState(() => _filter = f.$1),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          for (final item in filtered) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Q${item.question.qNum} (${item.question.type})',
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                        ),
                        const SizedBox(width: 8),
                        _StatusBadge(status: item.status, marks: item.earnedMarks),
                        const Spacer(),
                        DifficultyBadge(
                          difficultyId: isJam
                              ? jamTracker?.questions[item.question.id]?.difficulty
                              : unpgTracker?.difficulty[item.question.id],
                          compact: true,
                          onTap: () => showDifficultyPicker(
                            context,
                            title: 'Tag Difficulty • ${item.question.id}',
                            current: isJam
                                ? jamTracker?.questions[item.question.id]?.difficulty
                                : unpgTracker?.difficulty[item.question.id],
                            onSelected: (level) {
                              if (isJam) {
                                ref
                                    .read(jamTrackerProvider.notifier)
                                    .setDifficulty(item.question.id, level);
                              } else {
                                ref
                                    .read(unpgTrackerProvider.notifier)
                                    .setDifficulty(item.question.id, level);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    QuestionImageCard(
                      imageUrl: item.question.imageUrl,
                      title: '${item.question.year} • Q${item.question.qNum}',
                      fallbackText: item.question.questionText,
                      maxHeight: 200,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        Text(
                          'Your answer: ${item.userResponse.isEmpty ? '—' : item.userResponse}',
                          style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
                        ),
                        Text(
                          'Official Key: ${item.question.answerKey}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                    if (item.question.cleanExplanation.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        item.question.cleanExplanation,
                        style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant, height: 1.4),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          if (res.test.portal == ExamPortal.jam) ...[
            const SizedBox(height: 6),
            OutlinedButton.icon(
              onPressed: () => PdfService.openRemoteOrCached(
                context: context,
                url: AppConstants.jamOriginalPyqsPdf,
                filename: 'MA2005-2026_Original_PYQs.pdf',
                title: '22-Year Original PYQ Archive PDF',
              ),
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: const Text('Open 22-Year Original PYQ Archive PDF'),
            ),
          ],
        ],
      ),
    );
  }
}

class _ChartLegend extends StatelessWidget {
  const _ChartLegend(this.color, this.label);
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 11,
          height: 11,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
        ),
        const SizedBox(width: 7),
        Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status, required this.marks});
  final QuestionEvalStatus status;
  final double marks;

  @override
  Widget build(BuildContext context) {
    final (color, label) = switch (status) {
      QuestionEvalStatus.correct => (AppColors.success, '+${marks.toStringAsFixed(2)}'),
      QuestionEvalStatus.mta => (AppColors.info, 'MTA +${marks.toStringAsFixed(0)}'),
      QuestionEvalStatus.incorrect => (AppColors.danger, marks.toStringAsFixed(2)),
      QuestionEvalStatus.unattempted => (AppColors.muted, 'Skipped'),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: color),
      ),
    );
  }
}
