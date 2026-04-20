import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:lms_project/features/teachers/widgets/submission_marks_bar_chart.dart';
import 'package:lms_project/theme/app_shell.dart';
import 'package:lms_project/theme/app_theme.dart';

/// One bar chart per student; arrows move between students. Shows average mark
/// (and as % of 100 when every score is in \[0, 100\]).
class TeacherStudentWorksheetCarousel extends StatefulWidget {
  const TeacherStudentWorksheetCarousel({super.key, required this.teacherId});

  final String teacherId;

  @override
  State<TeacherStudentWorksheetCarousel> createState() =>
      _TeacherStudentWorksheetCarouselState();
}

class _TeacherStudentWorksheetCarouselState
    extends State<TeacherStudentWorksheetCarousel> {
  final PageController _pageController = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  double _average(List<double> values) {
    if (values.isEmpty) return 0;
    return values.reduce((a, b) => a + b) / values.length;
  }

  String _averageLabel(List<double> values) {
    if (values.isEmpty) return '—';
    final avg = _average(values);
    final asPct = values.isNotEmpty &&
        values.every((v) => v >= 0 && v <= 100);
    if (asPct) {
      return '${avg.toStringAsFixed(1)}%';
    }
    return avg.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('submissions')
          .where('teacherId', isEqualTo: widget.teacherId)
          .snapshots(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? [];
        final byStudent = <String, List<double>>{};
        for (final doc in docs) {
          final m = doc.data() as Map<String, dynamic>;
          if (m['assignmentType'] != 'Worksheet') continue;
          final sid = m['studentId'] as String? ?? '';
          if (sid.isEmpty) continue;
          final sc = m['score'];
          if (sc is! num) continue;
          byStudent.putIfAbsent(sid, () => []).add(sc.toDouble());
        }

        final entries = byStudent.entries.toList()
          ..sort((a, b) => a.key.compareTo(b.key));

        if (entries.isEmpty) {
          return const AppSurfaceCard(
            margin: EdgeInsets.only(bottom: 16),
            child: AppEmptyState(
              icon: Icons.bar_chart_rounded,
              title: 'No worksheet marks by student',
              message:
                  'When students submit worksheets and you enter marks, each learner will appear here with their own chart.',
            ),
          );
        }

        if (_index >= entries.length) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                _index = entries.length - 1;
                if (_pageController.hasClients) {
                  _pageController.jumpToPage(_index);
                }
              });
            }
          });
        }

        return AppSurfaceCard(
          margin: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppSectionTitle('Worksheet marks by student'),
              const SizedBox(height: 6),
              Text(
                'Use the arrows to move between students. The value is the average of saved marks (as % when all marks are 0–100).',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.mutedInk,
                    ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  IconButton(
                    tooltip: 'Previous student',
                    onPressed: _index > 0
                        ? () {
                            final next = _index - 1;
                            setState(() => _index = next);
                            _pageController.animateToPage(
                              next,
                              duration: const Duration(milliseconds: 280),
                              curve: Curves.easeOutCubic,
                            );
                          }
                        : null,
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Expanded(
                    child: Text(
                      'Student ${_index + 1} of ${entries.length}',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Next student',
                    onPressed: _index < entries.length - 1
                        ? () {
                            final next = _index + 1;
                            setState(() => _index = next);
                            _pageController.animateToPage(
                              next,
                              duration: const Duration(milliseconds: 280),
                              curve: Curves.easeOutCubic,
                            );
                          }
                        : null,
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
              SizedBox(
                height: 260,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: entries.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) {
                    final e = entries[i];
                    final scores = e.value;
                    final avgLabel = _averageLabel(scores);
                    final asPct = scores.every((v) => v >= 0 && v <= 100);

                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          StreamBuilder<DocumentSnapshot>(
                            stream: FirebaseFirestore.instance
                                .collection('users')
                                .doc(e.key)
                                .snapshots(),
                            builder: (context, nameSnap) {
                              final doc = nameSnap.data;
                              var name = 'Student';
                              if (doc != null && doc.exists) {
                                final m =
                                    doc.data() as Map<String, dynamic>?;
                                name = m?['name'] as String? ?? 'Student';
                              }
                              return Text(
                                name,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              );
                            },
                          ),
                          const SizedBox(height: 8),
                          Text(
                            asPct
                                ? 'Average: $avgLabel'
                                : 'Average mark: $avgLabel',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 12),
                          Expanded(
                            child: SubmissionMarksBarChart(
                              values: scores,
                              maxHeight: 100,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
