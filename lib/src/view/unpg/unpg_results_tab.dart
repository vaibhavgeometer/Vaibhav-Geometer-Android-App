import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaibhav_geometer_app/src/model/pdf/pdf_service.dart';
import 'package:vaibhav_geometer_app/src/model/unpg/unpg_models.dart';
import 'package:vaibhav_geometer_app/src/model/unpg/unpg_providers.dart';
import 'package:vaibhav_geometer_app/src/styles/app_colors.dart';
import 'package:vaibhav_geometer_app/src/widgets/common_widgets.dart';

class UnpgResultsTab extends ConsumerStatefulWidget {
  const UnpgResultsTab({super.key});

  @override
  ConsumerState<UnpgResultsTab> createState() => _UnpgResultsTabState();
}

class _UnpgResultsTabState extends ConsumerState<UnpgResultsTab> {
  String _view = 'students';
  String _search = '';
  int _selectedSemTopper = 4;

  @override
  Widget build(BuildContext context) {
    final asyncResults = ref.watch(unpgResultsProvider);
    final cs = Theme.of(context).colorScheme;

    return switch (asyncResults) {
      AsyncLoading() => const Center(child: CircularProgressIndicator()),
      AsyncError(:final error) => Center(child: Text('Failed to load results: $error')),
      AsyncData(value: final res) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final item in const [
                        ('students', 'Students (70)'),
                        ('toppers', 'Toppers'),
                        ('courses', 'Course Toppers'),
                        ('semesters', 'Sem Analytics'),
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(item.$2),
                            selected: _view == item.$1,
                            onSelected: (_) => setState(() => _view = item.$1),
                          ),
                        ),
                    ],
                  ),
                ),
                if (_view == 'students') ...[
                  const SizedBox(height: 8),
                  TextField(
                    decoration: const InputDecoration(
                      hintText: 'Search by name, roll no, last 3 digits, or enrollment...',
                      prefixIcon: Icon(Icons.search, size: 20),
                    ),
                    onChanged: (v) => setState(() => _search = v),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: switch (_view) {
              'toppers' => _buildToppers(res, cs),
              'courses' => _buildCourseToppers(res, cs),
              'semesters' => _buildSemesterProfiles(res, cs),
              _ => _buildStudentsList(res, cs),
            },
          ),
        ],
      ),
    };
  }

  Widget _buildStudentsList(UnpgResultsData res, ColorScheme cs) {
    final q = _search.trim().toLowerCase();
    final filtered = res.students.where((s) {
      if (q.isEmpty) return true;
      return s.name.toLowerCase().contains(q) ||
          s.roll.toLowerCase().contains(q) ||
          s.last3.toLowerCase().contains(q) ||
          s.enrollmentNo.toLowerCase().contains(q);
    }).toList();

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: filtered.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (_, idx) {
        final s = filtered[idx];
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.cyan.withValues(alpha: 0.16),
              foregroundColor: AppColors.cyan,
              child: Text(
                s.overallCgpaRank != null ? '#${s.overallCgpaRank}' : '—',
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
              ),
            ),
            title: Text(
              s.name,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
            ),
            subtitle: Text(
              'Roll: ${s.roll} • ${s.statusDesc}\n'
              'CGPA: ${s.finalCgpa?.toStringAsFixed(2) ?? '—'}  •  Latest SGPA: ${s.latestSgpa?.toStringAsFixed(2) ?? '—'}',
              style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
            ),
            isThreeLine: true,
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showStudentDetail(s),
          ),
        );
      },
    );
  }

  void _showStudentDetail(UnpgStudent s) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        maxChildSize: 0.94,
        builder: (_, controller) {
          final cs = Theme.of(ctx).colorScheme;
          return ListView(
            controller: controller,
            padding: EdgeInsets.fromLTRB(
              16,
              0,
              16,
              24 + MediaQuery.paddingOf(ctx).bottom,
            ),
            children: [
              Text(s.name, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text(
                'Roll: ${s.roll} • Enrollment: ${s.enrollmentNo}',
                style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
              ),
              Text(
                'Father: ${s.fatherName} • Mother: ${s.motherName}',
                style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: StatTile(
                      label: 'Final CGPA',
                      value: s.finalCgpa?.toStringAsFixed(2) ?? '—',
                      color: AppColors.cyan,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: StatTile(
                      label: 'Rank',
                      value: s.overallCgpaRank != null ? '#${s.overallCgpaRank}' : '—',
                      color: AppColors.warning,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: StatTile(
                      label: 'Credits',
                      value: '${s.totalCredits}',
                      color: AppColors.success,
                    ),
                  ),
                ],
              ),
              if (s.carryOvers.isNotEmpty) ...[
                const SizedBox(height: 10),
                Card(
                  color: AppColors.warning.withValues(alpha: 0.1),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Text(
                      'Carry-overs: ${s.carryOvers.join(" ")}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.warning,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
              if (s.absolutePdfUrl.isNotEmpty) ...[
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => PdfService.openRemoteOrCached(
                    context: context,
                    url: s.absolutePdfUrl,
                    filename: 'UNPG_${s.roll}_Marksheet.pdf',
                    title: '4-Semester Grade Sheet PDF',
                  ),
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: const Text('Open 4-Semester Grade Sheet PDF'),
                ),
              ],
              const SizedBox(height: 14),
              for (final sem in s.semesters) ...[
                Card(
                  child: ExpansionTile(
                    initiallyExpanded: sem.semester == s.semesters.last.semester,
                    title: Text(
                      'Semester ${sem.semester} • SGPA ${sem.sgpa?.toStringAsFixed(2) ?? '—'}',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                    ),
                    subtitle: Text(
                      'Result: ${sem.result}  •  ${sem.subjects.length} papers',
                      style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                    ),
                    children: [
                      for (final p in sem.subjects)
                        ListTile(
                          dense: true,
                          title: Text(
                            '${p.code} — ${p.title}',
                            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            'Ext: ${p.extTheory} • Int: ${p.intTheory} • Pract: ${p.extPract}/${p.intPract}',
                            style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
                          ),
                          trailing: Text(
                            '${p.obtMarks} (${p.grade})',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12.5,
                              color: AppColors.cyan,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildToppers(UnpgResultsData res, ColorScheme cs) {
    final semList = res.semesterToppers[_selectedSemTopper] ?? const [];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        const SectionHeader(title: 'Overall CGPA Toppers (Sem I–IV)'),
        const SizedBox(height: 8),
        for (final s in res.overallToppers.take(10)) ...[
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: (s.overallCgpaRank == 1 ? AppColors.warning : AppColors.cyan)
                    .withValues(alpha: 0.18),
                foregroundColor: s.overallCgpaRank == 1 ? AppColors.warning : AppColors.cyan,
                child: Text(
                  '#${s.overallCgpaRank ?? '-'}',
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                ),
              ),
              title: Text(
                s.name,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
              ),
              subtitle: Text(
                'Roll: ${s.roll}',
                style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
              ),
              trailing: Text(
                s.finalCgpa?.toStringAsFixed(2) ?? '—',
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                  color: AppColors.success,
                ),
              ),
              onTap: () => _showStudentDetail(s),
            ),
          ),
          const SizedBox(height: 6),
        ],
        const SizedBox(height: 16),
        const SectionHeader(title: 'Semester Toppers'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final sem in [1, 2, 3, 4])
              ChoiceChip(
                label: Text('Sem $sem'),
                selected: _selectedSemTopper == sem,
                onSelected: (_) => setState(() => _selectedSemTopper = sem),
              ),
          ],
        ),
        const SizedBox(height: 8),
        for (final t in semList) ...[
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.indigo.withValues(alpha: 0.18),
                foregroundColor: AppColors.indigo,
                child: Text(
                  '#${t.rank}',
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                ),
              ),
              title: Text(
                t.name,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
              ),
              subtitle: Text(t.label, style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant)),
              trailing: Text(
                t.scoreLabel,
                style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.cyan),
              ),
            ),
          ),
          const SizedBox(height: 6),
        ],
      ],
    );
  }

  Widget _buildCourseToppers(UnpgResultsData res, ColorScheme cs) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: res.subjectToppers.length,
      separatorBuilder: (_, _) => const SizedBox(height: 6),
      itemBuilder: (_, idx) {
        final t = res.subjectToppers[idx];
        return Card(
          child: ListTile(
            title: Text(t.label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            subtitle: Text(
              '${t.name} • Roll ${t.roll}',
              style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                t.scoreLabel,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 11.5,
                  color: AppColors.success,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSemesterProfiles(UnpgResultsData res, ColorScheme cs) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        for (final sp in res.semesterProfiles) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Semester ${sp.roman} (${sp.semester})',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${sp.passPercentage.toStringAsFixed(1)}% Pass',
                          style: const TextStyle(
                            color: AppColors.success,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Total: ${sp.totalStudents} • Passed: ${sp.passed} • Promoted: ${sp.promoted} • Absent: ${sp.absent}',
                    style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                  ),
                  Text(
                    'SGPA — High: ${sp.highSgpa.toStringAsFixed(2)} • Avg: ${sp.avgSgpa.toStringAsFixed(2)} • Low: ${sp.lowSgpa.toStringAsFixed(2)}',
                    style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                  ),
                  if (sp.gradesDist.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 120,
                      child: BarChart(
                        BarChartData(
                          borderData: FlBorderData(show: false),
                          gridData: const FlGridData(show: false),
                          titlesData: FlTitlesData(
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (val, _) {
                                  final keys = sp.gradesDist.keys.toList();
                                  final i = val.toInt();
                                  if (i < 0 || i >= keys.length) return const SizedBox.shrink();
                                  return Text(
                                    keys[i],
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          barGroups: [
                            for (var i = 0; i < sp.gradesDist.length; i++)
                              BarChartGroupData(
                                x: i,
                                barRods: [
                                  BarChartRodData(
                                    toY: sp.gradesDist.values.elementAt(i).toDouble(),
                                    color: AppColors.indigo,
                                    width: 14,
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(4),
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  if (sp.absolutePdfUrl.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () => PdfService.openRemoteOrCached(
                        context: context,
                        url: sp.absolutePdfUrl,
                        filename: 'UNPG_Semester_${sp.semester}_Results.pdf',
                        title: 'Semester ${sp.roman} Result PDF',
                      ),
                      icon: const Icon(Icons.picture_as_pdf_outlined, size: 17),
                      label: Text('Open Semester ${sp.roman} Result PDF'),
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
