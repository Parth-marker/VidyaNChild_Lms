import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:lms_project/features/auth/auth_provider/auth_provider.dart';
import 'package:lms_project/features/auth/login_page.dart';
import 'package:lms_project/features/games/quiz_storage.dart';
import 'package:lms_project/features/student_services/ai_study_plan_page.dart';
import 'package:lms_project/features/student_services/student_assignment_provider.dart';
import 'package:lms_project/theme/app_bottom_nav.dart';
import 'package:lms_project/theme/app_shell.dart';
import 'package:lms_project/theme/app_theme.dart';

class StudentIdAnalyticsPage extends StatelessWidget {
  const StudentIdAnalyticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    final assignments = context.read<StudentAssignmentProvider>();

    return AppPageScaffold(
      title: 'Progress',
      subtitle: 'Your profile, quiz trend, and learning support in one place.',
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (currentUser != null)
            StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(currentUser.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                final data = snapshot.data?.data() as Map<String, dynamic>?;
                final name = data?['name'] as String? ?? 'Student';
                return _ProfileCard(name: name, email: currentUser.email ?? '');
              },
            ),
          const SizedBox(height: 16),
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
                            label: 'Math Blitz',
                            value: '${data['quickScore'] ?? 0}',
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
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
      'quickScore': await QuizStorage.getBestScore(),
      'seqScore': await QuizStorage.getSequenceBestScore(),
    };
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.name, required this.email});

  final String name;
  final String email;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.tertiary.withValues(alpha: 0.26),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.person_rounded,
              color: AppColors.primary,
              size: 30,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  email,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: AppColors.mutedInk),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () async {
              final authProvider = context.read<AuthProvider>();
              await authProvider.logout();
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
            child: const Text('Log out'),
          ),
        ],
      ),
    );
  }
}
