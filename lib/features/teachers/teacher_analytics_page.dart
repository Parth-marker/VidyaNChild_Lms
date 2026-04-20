import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:lms_project/features/teachers/teacher_bottom_nav.dart';
import 'package:lms_project/features/teachers/teacher_provider.dart';
import 'package:lms_project/features/teachers/widgets/teacher_student_worksheet_carousel.dart';
import 'package:lms_project/theme/app_shell.dart';
import 'package:lms_project/theme/app_theme.dart';

class TeacherAnalyticsPage extends StatefulWidget {
  const TeacherAnalyticsPage({super.key});

  @override
  State<TeacherAnalyticsPage> createState() => _TeacherAnalyticsPageState();
}

class _TeacherAnalyticsPageState extends State<TeacherAnalyticsPage> {
  @override
  void initState() {
    super.initState();
    context.read<TeacherProvider>().loadDashboard();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    final teacherId = currentUser?.uid;
    final teacher = context.watch<TeacherProvider>();

    return AppPageScaffold(
      title: 'Analytics',
      subtitle:
          'Monitor account details, published work, and submission momentum.',
      bottomNavigationBar: const TeacherBottomNavBar(currentIndex: 3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSurfaceCard(
            margin: const EdgeInsets.only(bottom: 16),
            child: Row(
              children: [
                Expanded(
                  child: AppStatPill(
                    label: 'Drafts',
                    value: '${teacher.drafts.length}',
                    color: AppColors.secondary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppStatPill(
                    label: 'Uploads',
                    value: '${teacher.uploads.length}',
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          if (teacherId != null) ...[
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('quizSubmissions')
                  .where('teacherId', isEqualTo: teacherId)
                  .snapshots(),
              builder: (context, snapshot) {
                final docs = snapshot.data?.docs ?? [];
                final average = docs.isEmpty
                    ? 0.0
                    : docs
                              .map(
                                (doc) =>
                                    ((doc.data()
                                                as Map<
                                                  String,
                                                  dynamic
                                                >)['percentage']
                                            as num?)
                                        ?.toDouble() ??
                                    0,
                              )
                              .reduce((a, b) => a + b) /
                          docs.length;
                return AppSurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AppSectionTitle('Class snapshot'),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: AppStatPill(
                              label: 'Average quiz score',
                              value: '${average.toStringAsFixed(0)}%',
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: AppStatPill(
                              label: 'Submissions',
                              value: '${docs.length}',
                              color: AppColors.secondary,
                            ),
                          ),
                        ],
                      ),
                      if (docs.isEmpty) ...[
                        const SizedBox(height: 16),
                        const AppEmptyState(
                          icon: Icons.analytics_outlined,
                          title: 'No class analytics yet',
                          message:
                              'Submission data will appear after students start handing in work.',
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            TeacherStudentWorksheetCarousel(teacherId: teacherId),
          ],
        ],
      ),
    );
  }
}
