import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:lms_project/features/auth/auth_provider/auth_provider.dart';
import 'package:lms_project/features/auth/login_page.dart';
import 'package:lms_project/features/teachers/teacher_bottom_nav.dart';
import 'package:lms_project/features/teachers/teacher_provider.dart';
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
          if (currentUser != null)
            StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(currentUser.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                final data = snapshot.data?.data() as Map<String, dynamic>?;
                final name = data?['name'] as String? ?? 'Teacher';
                return _TeacherProfile(
                  name: name,
                  email: currentUser.email ?? '',
                );
              },
            ),
          const SizedBox(height: 16),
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
          if (teacherId != null)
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
        ],
      ),
    );
  }
}

class _TeacherProfile extends StatelessWidget {
  const _TeacherProfile({required this.name, required this.email});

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
              Icons.school_rounded,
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
