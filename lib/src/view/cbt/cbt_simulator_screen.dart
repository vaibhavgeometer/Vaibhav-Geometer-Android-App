import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaibhav_geometer_app/src/model/cbt/cbt_models.dart';
import 'package:vaibhav_geometer_app/src/model/jam/jam_providers.dart';
import 'package:vaibhav_geometer_app/src/model/settings/app_settings.dart';
import 'package:vaibhav_geometer_app/src/model/unpg/unpg_providers.dart';
import 'package:vaibhav_geometer_app/src/styles/app_colors.dart';
import 'package:vaibhav_geometer_app/src/utils/url_helper.dart';
import 'package:vaibhav_geometer_app/src/view/cbt/cbt_results_screen.dart';
import 'package:vaibhav_geometer_app/src/view/tools/calculator_screen.dart';
import 'package:vaibhav_geometer_app/src/widgets/common_widgets.dart';
import 'package:vaibhav_geometer_app/src/widgets/question_image_viewer.dart';

class CbtSimulatorScreen extends ConsumerStatefulWidget {
  const CbtSimulatorScreen({
    super.key,
    required this.test,
    this.mode = CbtMode.official,
    this.initialIndex = 0,
  });

  final MockTest test;
  final CbtMode mode;
  final int initialIndex;

  @override
  ConsumerState<CbtSimulatorScreen> createState() => _CbtSimulatorScreenState();
}

class _CbtSimulatorScreenState extends ConsumerState<CbtSimulatorScreen> {
  late int _currentIndex;
  final Map<int, dynamic> _responses = {};
  final Set<int> _visited = {};
  final Set<int> _markedForReview = {};
  final Set<int> _checkedPractice = {};
  late final TextEditingController _natController;
  Timer? _timer;
  late int _secondsRemaining;
  int _elapsedSeconds = 0;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, (widget.test.questions.length - 1).clamp(0, 9999));
    _visited.add(_currentIndex);
    _natController = TextEditingController();
    _secondsRemaining = widget.test.durationMinutes * 60;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _elapsedSeconds++;
        if (widget.mode == CbtMode.official) {
          _secondsRemaining--;
          if (_secondsRemaining <= 0) {
            _timer?.cancel();
            _submitTest(autoSubmitted: true);
          }
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _natController.dispose();
    super.dispose();
  }

  void _haptic() {
    if (ref.read(appSettingsProvider).hapticsEnabled) {
      HapticFeedback.selectionClick();
    }
  }

  void _jumpTo(int idx) {
    if (idx < 0 || idx >= widget.test.questions.length) return;
    setState(() {
      _currentIndex = idx;
      _visited.add(idx);
      final q = widget.test.questions[idx];
      if (q.type == 'NAT') {
        _natController.text = (_responses[idx] ?? '').toString();
      }
    });
  }

  bool _hasResponse(int idx) {
    final r = _responses[idx];
    if (r is List<String>) return r.isNotEmpty;
    return r != null && r.toString().trim().isNotEmpty;
  }

  Color _paletteColor(int idx) {
    final answered = _hasResponse(idx);
    final marked = _markedForReview.contains(idx);
    if (answered && marked) return AppColors.cbtAnsweredMarked;
    if (marked) return AppColors.cbtMarked;
    if (answered) return AppColors.cbtAnswered;
    if (_visited.contains(idx)) return AppColors.cbtNotAnswered;
    return AppColors.cbtNotVisited;
  }

  String _formatClock(int totalSec) {
    final s = totalSec < 0 ? 0 : totalSec;
    final h = s ~/ 3600;
    final m = (s % 3600) ~/ 60;
    final sec = s % 60;
    if (h > 0) {
      return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
    }
    return '${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }

  void _confirmSubmit() {
    final total = widget.test.questions.length;
    final answered = List.generate(total, _hasResponse).where((e) => e).length;
    final marked = _markedForReview.length;

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Submit Test?'),
        content: Text(
          'Answered: $answered / $total\n'
          'Marked for Review: $marked\n'
          'Unattempted: ${total - answered}\n\n'
          'Are you sure you want to finish and view your analytics?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Continue')),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _submitTest();
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  Future<void> _submitTest({bool autoSubmitted = false}) async {
    _timer?.cancel();
    final result = CbtEvaluator.evaluateTest(
      test: widget.test,
      mode: widget.mode,
      responses: _responses,
      timeSpentSeconds: _elapsedSeconds,
    );

    if (widget.test.portal == ExamPortal.jam) {
      await ref
          .read(jamTrackerProvider.notifier)
          .recordScore(widget.test.id, result.totalMarksEarned, result.maxMarks);
    } else {
      await ref
          .read(unpgTrackerProvider.notifier)
          .recordScore(widget.test.id, result.totalMarksEarned, result.maxMarks);
    }

    if (!mounted) return;
    if (autoSubmitted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Time is up! Test auto-submitted.')));
    }
    await Navigator.of(context)
        .pushReplacement(MaterialPageRoute<void>(builder: (_) => CbtResultsScreen(result: result)));
  }

  void _showPaletteSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        final total = widget.test.questions.length;
        return SafeArea(
          top: false,
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.6,
            maxChildSize: 0.88,
            builder: (_, controller) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  children: [
                    const Text(
                      'Question Palette',
                      style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    Text(
                      '$total Questions',
                      style: TextStyle(
                        color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  children: [
                    _LegendDot(color: AppColors.cbtAnswered, label: 'Answered'),
                    _LegendDot(color: AppColors.cbtNotAnswered, label: 'Not Answered'),
                    _LegendDot(color: AppColors.cbtMarked, label: 'Marked'),
                    _LegendDot(color: AppColors.cbtAnsweredMarked, label: 'Ans + Marked'),
                    _LegendDot(color: AppColors.cbtNotVisited, label: 'Not Visited'),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: GridView.builder(
                  controller: controller,
                  padding: const EdgeInsets.all(14),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 6,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                  ),
                  itemCount: total,
                  itemBuilder: (_, idx) {
                    final color = _paletteColor(idx);
                    final isCurrent = idx == _currentIndex;
                    return InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () {
                        Navigator.of(ctx).pop();
                        _jumpTo(idx);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: isCurrent ? 1.0 : 0.25),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isCurrent ? Colors.white : color,
                            width: isCurrent ? 2 : 1,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${idx + 1}',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13.5,
                            color: isCurrent ? Colors.white : color,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      _confirmSubmit();
                    },
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Submit Test'),
                  ),
                ),
              ),
            ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final q = widget.test.questions[_currentIndex];
    final isJam = q.portal == ExamPortal.jam;

    final jamTracker = isJam ? ref.watch(jamTrackerProvider) : null;
    final unpgTracker = !isJam ? ref.watch(unpgTrackerProvider) : null;

    final isSolved = isJam
        ? (jamTracker?.questions[q.id]?.solved ?? false)
        : (unpgTracker?.solved.containsKey(q.id) ?? false);
    final difficulty = isJam
        ? jamTracker?.questions[q.id]?.difficulty
        : unpgTracker?.difficulty[q.id];

    final showPracticeFeedback =
        widget.mode == CbtMode.practice && _checkedPractice.contains(_currentIndex);
    final practiceEval = showPracticeFeedback
        ? CbtEvaluator.evaluateSingle(q, _responses[_currentIndex])
        : null;

    final timerLow = widget.mode == CbtMode.official && _secondsRemaining < 300;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Exit Test?'),
            content: const Text('Your current test responses will not be submitted.'),
            actions: [
              TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Stay')),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
                onPressed: () {
                  Navigator.of(ctx).pop();
                  Navigator.of(context).pop();
                },
                child: const Text('Exit'),
              ),
            ],
          ),
        );
      },
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.test.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
              ),
              Text(
                '${widget.mode == CbtMode.official ? 'Official CBT' : 'Practice Mode'} • Q${_currentIndex + 1}/${widget.test.questions.length}',
                style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
              ),
            ],
          ),
          actions: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: (timerLow ? AppColors.danger : cs.primary).withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _formatClock(widget.mode == CbtMode.official ? _secondsRemaining : _elapsedSeconds),
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: timerLow ? AppColors.danger : cs.primary,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Scientific Calculator',
              onPressed: () => showCalculatorSheet(context),
              icon: const Icon(Icons.calculate_outlined, size: 22),
            ),
            IconButton(
              tooltip: 'Question Palette',
              onPressed: _showPaletteSheet,
              icon: const Icon(Icons.grid_view_rounded, size: 21),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 24),
          children: [
            // Question meta strip
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _TypePill(type: q.type),
                _MetaPill(
                  text:
                      '+${q.marks}${q.negativeMarks > 0 ? ' / -${q.negativeMarks}' : ' (No Neg)'}',
                  color: cs.primary,
                ),
                DifficultyBadge(
                  difficultyId: difficulty,
                  compact: true,
                  onTap: () => showDifficultyPicker(
                    context,
                    title: 'Tag Difficulty • ${q.id}',
                    current: difficulty,
                    onSelected: (level) {
                      if (isJam) {
                        ref.read(jamTrackerProvider.notifier).setDifficulty(q.id, level);
                      } else {
                        ref.read(unpgTrackerProvider.notifier).setDifficulty(q.id, level);
                      }
                    },
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () {
                    _haptic();
                    if (isJam) {
                      ref.read(jamTrackerProvider.notifier).toggleSolved(q.id);
                    } else {
                      ref.read(unpgTrackerProvider.notifier).toggleSolved(q.id);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: (isSolved ? AppColors.success : AppColors.muted).withValues(
                        alpha: 0.14,
                      ),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: (isSolved ? AppColors.success : AppColors.muted).withValues(
                          alpha: 0.4,
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isSolved ? Icons.check_circle : Icons.circle_outlined,
                          size: 13,
                          color: isSolved ? AppColors.success : AppColors.muted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isSolved ? 'Solved' : 'Mark Solved',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: isSolved ? AppColors.success : AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (q.topic.isNotEmpty || q.subTopic.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                '${q.year} • ${q.topic}${q.subTopic.isNotEmpty ? ' › ${q.subTopic}' : ''}',
                style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
              ),
            ],
            const SizedBox(height: 12),

            // Official Screenshot Viewer
            QuestionImageCard(
              imageUrl: q.imageUrl,
              title: '${q.year} • Q${q.qNum}',
              fallbackText: q.questionText,
              maxHeight: 330,
            ),
            const SizedBox(height: 16),

            // Response Inputs (MCQ / MSQ / NAT)
            if (q.type == 'MCQ') _buildMcqInput(q),
            if (q.type == 'MSQ') _buildMsqInput(q),
            if (q.type == 'NAT') _buildNatInput(q),

            // Practice Mode Instant Verification
            if (widget.mode == CbtMode.practice) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () {
                  _haptic();
                  setState(() {
                    if (_checkedPractice.contains(_currentIndex)) {
                      _checkedPractice.remove(_currentIndex);
                    } else {
                      _checkedPractice.add(_currentIndex);
                    }
                  });
                },
                icon: Icon(
                  showPracticeFeedback ? Icons.visibility_off_outlined : Icons.fact_check_outlined,
                ),
                label: Text(showPracticeFeedback ? 'Hide Answer' : 'Check Answer & Key'),
              ),
              if (showPracticeFeedback && practiceEval != null) ...[
                const SizedBox(height: 10),
                _PracticeFeedbackCard(eval: practiceEval, videos: widget.test.videos),
              ],
            ],
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            decoration: BoxDecoration(
              color: cs.surface,
              border: Border(top: BorderSide(color: cs.outline)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        _haptic();
                        setState(() {
                          _responses.remove(_currentIndex);
                          _natController.clear();
                        });
                      },
                      icon: const Icon(Icons.clear, size: 17),
                      label: const Text('Clear'),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        _haptic();
                        setState(() {
                          if (_markedForReview.contains(_currentIndex)) {
                            _markedForReview.remove(_currentIndex);
                          } else {
                            _markedForReview.add(_currentIndex);
                          }
                        });
                      },
                      icon: Icon(
                        _markedForReview.contains(_currentIndex)
                            ? Icons.bookmark
                            : Icons.bookmark_border,
                        size: 17,
                        color: AppColors.cbtMarked,
                      ),
                      label: Text(
                        _markedForReview.contains(_currentIndex) ? 'Unmark' : 'Review',
                        style: const TextStyle(color: AppColors.cbtMarked),
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: _confirmSubmit,
                      child: const Text(
                        'Submit',
                        style: TextStyle(color: AppColors.success, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _currentIndex > 0 ? () => _jumpTo(_currentIndex - 1) : null,
                        icon: const Icon(Icons.arrow_back, size: 18),
                        label: const Text('Previous'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _currentIndex < widget.test.questions.length - 1
                            ? () => _jumpTo(_currentIndex + 1)
                            : _confirmSubmit,
                        icon: Icon(
                          _currentIndex < widget.test.questions.length - 1
                              ? Icons.arrow_forward
                              : Icons.done_all,
                          size: 18,
                        ),
                        label: Text(
                          _currentIndex < widget.test.questions.length - 1
                              ? 'Save & Next'
                              : 'Finish',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMcqInput(ExamQuestion q) {
    final cs = Theme.of(context).colorScheme;
    final selected = _responses[_currentIndex]?.toString();
    final labels = const ['A', 'B', 'C', 'D'];
    return Row(
      children: [
        for (final opt in labels)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  _haptic();
                  setState(() {
                    if (selected == opt) {
                      _responses.remove(_currentIndex);
                    } else {
                      _responses[_currentIndex] = opt;
                    }
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: selected == opt
                        ? cs.primary.withValues(alpha: 0.2)
                        : cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected == opt ? cs.primary : cs.outline,
                      width: selected == opt ? 2 : 1,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    opt,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: selected == opt ? cs.primary : cs.onSurface,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMsqInput(ExamQuestion q) {
    final cs = Theme.of(context).colorScheme;
    final current = List<String>.from((_responses[_currentIndex] as List<String>?) ?? const []);
    final labels = const ['A', 'B', 'C', 'D'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'MSQ — Select ALL correct options',
          style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final opt in labels)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      _haptic();
                      setState(() {
                        if (current.contains(opt)) {
                          current.remove(opt);
                        } else {
                          current.add(opt);
                        }
                        if (current.isEmpty) {
                          _responses.remove(_currentIndex);
                        } else {
                          _responses[_currentIndex] = current;
                        }
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: current.contains(opt)
                            ? AppColors.indigo.withValues(alpha: 0.24)
                            : cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: current.contains(opt) ? AppColors.indigo : cs.outline,
                          width: current.contains(opt) ? 2 : 1,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            current.contains(opt) ? Icons.check_box : Icons.check_box_outline_blank,
                            size: 16,
                            color: current.contains(opt) ? AppColors.violet : cs.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            opt,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: current.contains(opt) ? AppColors.violet : cs.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildNatInput(ExamQuestion q) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'NAT — Numerical Answer Type (tolerance ±0.001)',
          style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _natController,
          keyboardType: const TextInputType.numberWithOptions(signed: true, decimal: true),
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
          decoration: const InputDecoration(
            hintText: 'Enter numerical answer...',
            prefixIcon: Icon(Icons.pin_outlined),
          ),
          onChanged: (val) {
            if (val.trim().isEmpty) {
              _responses.remove(_currentIndex);
            } else {
              _responses[_currentIndex] = val.trim();
            }
            setState(() {});
          },
        ),
      ],
    );
  }
}

class _PracticeFeedbackCard extends StatelessWidget {
  const _PracticeFeedbackCard({required this.eval, required this.videos});

  final EvaluatedQuestionResult eval;
  final List<VideoSolution> videos;

  @override
  Widget build(BuildContext context) {
    final Color color;
    final String heading;
    switch (eval.status) {
      case QuestionEvalStatus.correct:
        color = AppColors.success;
        heading = 'Correct! (+${eval.earnedMarks})';
      case QuestionEvalStatus.mta:
        color = AppColors.info;
        heading = 'Marks to All (+${eval.earnedMarks})';
      case QuestionEvalStatus.incorrect:
        color = AppColors.danger;
        heading = 'Incorrect (${eval.earnedMarks})';
      case QuestionEvalStatus.unattempted:
        color = AppColors.warning;
        heading = 'Official Key Revealed';
    }

    return Card(
      color: color.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: color.withValues(alpha: 0.45)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: color, size: 18),
                const SizedBox(width: 8),
                Text(
                  heading,
                  style: TextStyle(fontWeight: FontWeight.w800, color: color),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Official Answer Key: ${eval.question.answerKey}',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
            ),
            if (eval.question.cleanExplanation.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                eval.question.cleanExplanation,
                style: const TextStyle(fontSize: 12.5, height: 1.45),
              ),
            ],
            if (videos.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final v in videos)
                    ActionChip(
                      avatar: const Icon(Icons.play_circle_fill, size: 16, color: AppColors.danger),
                      label: Text(v.title, style: const TextStyle(fontSize: 11.5)),
                      onPressed: () => openExternalUrl(context, v.url),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TypePill extends StatelessWidget {
  const _TypePill({required this.type});
  final String type;

  @override
  Widget build(BuildContext context) {
    final color = switch (type) {
      'MSQ' => AppColors.violet,
      'NAT' => AppColors.warning,
      _ => AppColors.cyan,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        type,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: color),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.text, required this.color});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}
