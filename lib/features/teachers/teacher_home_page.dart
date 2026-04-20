import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:lms_project/features/auth/auth_provider/auth_provider.dart';
import 'package:lms_project/features/auth/login_page.dart';
import 'package:lms_project/features/teachers/teacher_bottom_nav.dart';
import 'package:lms_project/features/teachers/teacher_provider.dart';
import 'package:lms_project/features/teachers/teacher_search_results_page.dart';
import 'package:lms_project/features/teachers/teacher_tasks_page.dart';
import 'package:lms_project/theme/app_shell.dart';
import 'package:lms_project/theme/app_theme.dart';

class TeacherHomePage extends StatefulWidget {
  const TeacherHomePage({super.key});

  @override
  State<TeacherHomePage> createState() => _TeacherHomePageState();
}

class _TeacherHomePageState extends State<TeacherHomePage> {
  Future<void> _logout() async {
    final authProvider = context.read<AuthProvider>();
    await authProvider.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  void initState() {
    super.initState();
    context.read<TeacherProvider>().loadDashboard();
  }

  @override
  Widget build(BuildContext context) {
    final teacher = context.watch<TeacherProvider>();
    final currentUser = FirebaseAuth.instance.currentUser;

    return AppPageScaffold(
      title: 'Teacher Home',
      subtitle:
          'Draft faster, publish clearly, and keep class activity visible.',
      bottomNavigationBar: const TeacherBottomNavBar(currentIndex: 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          currentUser == null
              ? const SizedBox.shrink()
              : StreamBuilder<DocumentSnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('users')
                      .doc(currentUser.uid)
                      .snapshots(),
                  builder: (context, snapshot) {
                    final data = snapshot.data?.data() as Map<String, dynamic>?;
                    final userName = data?['name'] as String? ?? 'Teacher';
                    return _TeacherHero(
                      userName: userName,
                      email: currentUser.email ?? '',
                      onLogout: _logout,
                    );
                  },
                ),
          const SizedBox(height: 16),
          AppSearchPrompt(
            hintText: 'Search drafts, assignments, and uploads',
            readOnly: true,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const TeacherSearchResultsPage(),
                ),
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
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppStatPill(
                    label: 'Uploads',
                    value: '${teacher.uploads.length}',
                    color: AppColors.secondary,
                  ),
                ),
              ],
            ),
          ),
          AppSurfaceCard(
            margin: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppSectionTitle('Recent drafts'),
                const SizedBox(height: 10),
                if (teacher.drafts.isEmpty)
                  const AppEmptyState(
                    icon: Icons.edit_note_rounded,
                    title: 'No drafts yet',
                    message:
                        'Start a worksheet or lesson and it will appear here.',
                  )
                else
                  ...teacher.drafts
                      .take(3)
                      .map(
                        (draft) => _TeacherDraftTile(
                          title: draft['title'] as String? ?? 'Untitled draft',
                          subtitle:
                              draft['assignmentType'] as String? ?? 'Draft',
                        ),
                      ),
              ],
            ),
          ),
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: teacher.completionStats(),
            builder: (context, snapshot) {
              final assignments = (snapshot.data ?? [])
                  .where((a) => (a['status'] as String?) == 'published')
                  .take(3)
                  .toList();
              return AppSurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppSectionTitle('Active assignments'),
                    const SizedBox(height: 10),
                    if (assignments.isEmpty)
                      const AppEmptyState(
                        icon: Icons.assignment_rounded,
                        title: 'Nothing published yet',
                        message:
                            'Publish a task and monitor engagement from here.',
                      )
                    else
                      ...assignments.map(
                        (assignment) => _PublishedTile(
                          assignment: assignment,
                          teacher: teacher,
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const TeacherTasksPage()),
              );
            },
            child: const Text('Open task studio'),
          ),
        ],
      ),
    );
  }
}

class _TeacherHero extends StatelessWidget {
  const _TeacherHero({
    required this.userName,
    required this.email,
    required this.onLogout,
  });

  final String userName;
  final String email;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome, $userName',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: Colors.white,
              fontSize: 30,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.school_rounded,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: onLogout,
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                  child: const Text(
                    'Log out',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TeacherDraftTile extends StatelessWidget {
  const _TeacherDraftTile({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.secondary.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.edit_note_rounded, color: AppColors.secondary),
      ),
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      subtitle: Text(
        subtitle,
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: AppColors.mutedInk),
      ),
      trailing: const Icon(Icons.chevron_right_rounded),
    );
  }
}

class _PublishedTile extends StatelessWidget {
  const _PublishedTile({required this.assignment, required this.teacher});

  final Map<String, dynamic> assignment;
  final TeacherProvider teacher;

  @override
  Widget build(BuildContext context) {
    final assignmentId = assignment['id'] as String? ?? '';
    final title = assignment['title'] as String? ?? 'Assignment';

    return StreamBuilder<Map<String, int>>(
      stream: teacher.getSubmissionStats(assignmentId),
      builder: (context, snapshot) {
        final stats =
            snapshot.data ?? {'total': 0, 'submitted': 0, 'percentage': 0};
        final submitted = stats['submitted'] ?? 0;
        final total = stats['total'] ?? 0;
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.tertiary.withValues(alpha: 0.24),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.assignment_turned_in_rounded,
              color: AppColors.primary,
            ),
          ),
          title: Text(title, style: Theme.of(context).textTheme.titleMedium),
          subtitle: Text(
            '$submitted of $total submitted',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.mutedInk),
          ),
          trailing: Text(
            '${stats['percentage'] ?? 0}%',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: AppColors.primary),
          ),
        );
      },
    );
  }
}
