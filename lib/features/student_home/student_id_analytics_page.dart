import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:lms_project/features/games/quiz_storage.dart';
import 'package:lms_project/features/shared/academic_constants.dart';
import 'package:lms_project/features/student_services/ai_study_plan_page.dart';
import 'package:lms_project/features/student_services/student_assignment_provider.dart';
import 'package:lms_project/features/teachers/widgets/submission_marks_bar_chart.dart';
import 'package:lms_project/theme/app_bottom_nav.dart';
import 'package:lms_project/theme/app_shell.dart';
import 'package:lms_project/theme/app_theme.dart';

class StudentIdAnalyticsPage extends StatelessWidget {
  const StudentIdAnalyticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final assignments = context.read<StudentAssignmentProvider>();
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return AppPageScaffold(
      title: 'Progress',
      subtitle: 'Your profile, quiz trend, and learning support in one place.',
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (uid.isNotEmpty) _StudentClassLevelCard(uid: uid),
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: assignments.getMyQuizSubmissions(),
            builder: (context, snapshot) {
              final submissions = snapshot.data ?? [];
              final avg = submissions.isEmpty
                  ? 0.0
                  : submissions
                            .map(
                              (s) => (s['percentage'] as num?)?.toDouble() ?? 0,
                            )
                            .reduce((a, b) => a + b) /
                        submissions.length;
              return AppSurfaceCard(
                margin: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppSectionTitle('Quiz performance'),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: AppStatPill(
                            label: 'Average',
                            value: '${avg.toStringAsFixed(0)}%',
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppStatPill(
                            label: 'Attempts',
                            value: '${submissions.length}',
                            color: AppColors.secondary,
                          ),
                        ),
                      ],
                    ),
                    if (submissions.isEmpty) ...[
                      const SizedBox(height: 16),
                      const AppEmptyState(
                        icon: Icons.show_chart_rounded,
                        title: 'No quiz history yet',
                        message:
                            'Finish your first quiz to start building your progress record.',
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: assignments.getMySubmissions(),
            builder: (context, snapshot) {
              final docs = snapshot.data ?? [];
              final worksheetRows = docs.where((m) {
                return m['assignmentType'] == 'Worksheet' &&
                    m['score'] != null;
              }).toList();
              final scores = worksheetRows
                  .map((m) => m['score'])
                  .whereType<num>()
                  .map((n) => n.toDouble())
                  .toList();

              double mean(List<double> v) {
                if (v.isEmpty) return 0;
                return v.reduce((a, b) => a + b) / v.length;
              }

              final avg = mean(scores);
              final asPct = scores.isNotEmpty &&
                  scores.every((v) => v >= 0 && v <= 100);
              final avgLine = scores.isEmpty
                  ? 'No graded worksheets yet'
                  : asPct
                      ? 'Average: ${avg.toStringAsFixed(1)}%'
                      : 'Average mark: ${avg.toStringAsFixed(1)}';

              return AppSurfaceCard(
                margin: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppSectionTitle('Worksheet marks'),
                    const SizedBox(height: 8),
                    Text(
                      'Bars use only your worksheet submissions that have a saved mark.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.mutedInk,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: Text(
                        avgLine,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (scores.isEmpty)
                      const AppEmptyState(
                        icon: Icons.bar_chart_rounded,
                        title: 'No worksheet marks yet',
                        message:
                            'After you submit worksheets and your teacher enters marks, your trend will show here.',
                      )
                    else
                      SizedBox(
                        height: 200,
                        child: SubmissionMarksBarChart(
                          values: scores,
                          maxHeight: 120,
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          FutureBuilder<Map<String, dynamic>>(
            future: _loadPuzzleSummary(),
            builder: (context, snapshot) {
              final data = snapshot.data ?? {};
              return AppSurfaceCard(
                margin: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppSectionTitle('Puzzle milestones'),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: AppStatPill(
                            label: 'Pattern Hunt',
                            value: '${data['seqScore'] ?? 0}',
                            color: AppColors.secondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          AppSurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppSectionTitle('AI study plan'),
                const SizedBox(height: 8),
                Text(
                  'Generate a tailored revision path based on topic, level, and weekly time.',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: AppColors.mutedInk),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const AIStudyPlanPage(),
                      ),
                    );
                  },
                  child: const Text('Create a study plan'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<Map<String, dynamic>> _loadPuzzleSummary() async {
    return {
      'seqScore': await QuizStorage.getSequenceBestScore(),
    };
  }
}

class _StudentClassLevelCard extends StatelessWidget {
  const _StudentClassLevelCard({required this.uid});

  final String uid;

  Future<void> _saveField(BuildContext context, Map<String, dynamic> patch) async {
    await FirebaseFirestore.instance.collection('users').doc(uid).set(
          patch,
          SetOptions(merge: true),
        );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Updated. Your assignment list will refresh.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .snapshots(),
      builder: (context, snap) {
        final data = snap.data?.data();
        final g = data?['gradeStandard'] as String? ??
            AcademicConstants.defaultGrade;
        final lv =
            data?['level'] as String? ?? AcademicConstants.defaultLevel;

        return AppSurfaceCard(
          margin: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppSectionTitle('Class standard & level'),
              const SizedBox(height: 6),
              Text(
                'These control which published assignments you see. Change anytime—no new account needed.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.mutedInk,
                    ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: g,
                decoration: const InputDecoration(labelText: 'Grade'),
                items: AcademicConstants.grades
                    .map(
                      (x) => DropdownMenuItem(value: x, child: Text(x)),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v == null) return;
                  _saveField(context, {'gradeStandard': v});
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: lv,
                decoration: const InputDecoration(labelText: 'Level'),
                items: AcademicConstants.levels
                    .map(
                      (x) => DropdownMenuItem(value: x, child: Text(x)),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v == null) return;
                  _saveField(context, {'level': v});
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
