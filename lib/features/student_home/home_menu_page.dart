import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'package:lms_project/features/auth/auth_provider/auth_provider.dart';
import 'package:lms_project/features/auth/login_page.dart';
import 'package:lms_project/features/games/quiz_storage.dart';
import 'package:lms_project/features/student_home/search_results_page.dart';
import 'package:lms_project/features/student_services/student_assignment_provider.dart';
import 'package:lms_project/theme/app_bottom_nav.dart';
import 'package:lms_project/theme/app_shell.dart';
import 'package:lms_project/theme/app_theme.dart';

class HomeMenuPage extends StatefulWidget {
  const HomeMenuPage({super.key});

  @override
  State<HomeMenuPage> createState() => _HomeMenuPageState();
}

class _HomeMenuPageState extends State<HomeMenuPage> {
  Future<void> _logout() async {
    final authProvider = context.read<AuthProvider>();
    await authProvider.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  Future<Map<String, dynamic>> _getLatestPuzzleScore() async {
    final seqScore = await QuizStorage.getSequenceBestScore();
    final seqBadge = await QuizStorage.getSequenceBestBadge();

    if (seqScore == null && seqBadge == null) {
      return {};
    }

    return {
      'seqScore': seqScore,
      'seqBadge': seqBadge,
    };
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    final assignments = context.read<StudentAssignmentProvider>();

    return AppPageScaffold(
      title: 'Student Home',
      subtitle: 'Stay on top of lessons, submissions, and small wins.',
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 0),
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
                    final userName = data?['name'] as String? ?? 'Student';
                    return _StudentHero(
                      userName: userName,
                      email: currentUser.email ?? '',
                      onLogout: _logout,
                    );
                  },
                ),
          const SizedBox(height: 16),
          AppSearchPrompt(
            hintText: 'Search for lessons, assignments, or math topics',
            readOnly: true,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SearchResultsPage()),
              );
            },
          ),
          const SizedBox(height: 18),
          FutureBuilder<Map<String, dynamic>>(
            future: _getLatestPuzzleScore(),
            builder: (context, snapshot) {
              final puzzleData = snapshot.data ?? {};
              if (puzzleData.isEmpty) return const SizedBox.shrink();
              return AppSurfaceCard(
                margin: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppSectionTitle('Recent puzzle results'),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: AppStatPill(
                            label: 'Pattern Hunt',
                            value: '${puzzleData['seqScore'] ?? 0} pts',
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
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: assignments.getMyQuizSubmissions(),
            builder: (context, snapshot) {
              final submissions = (snapshot.data ?? []).take(3).toList();
              return AppSurfaceCard(
                margin: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppSectionTitle('Recent submissions'),
                    const SizedBox(height: 10),
                    if (submissions.isEmpty)
                      const AppEmptyState(
                        icon: Icons.assignment_turned_in_rounded,
                        title: 'Nothing submitted yet',
                        message:
                            'Complete a quiz or worksheet and your latest progress will appear here.',
                      )
                    else
                      ...submissions.map(
                        (submission) => _SubmissionTile(
                          submission: submission,
                          assignmentProvider: assignments,
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: assignments.getRecentWorksheetsAndLessons(),
            builder: (context, snapshot) {
              final uploads = (snapshot.data ?? []).take(4).toList();
              return AppSurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppSectionTitle('New for you'),
                    const SizedBox(height: 10),
                    if (uploads.isEmpty)
                      const AppEmptyState(
                        icon: Icons.library_books_rounded,
                        title: 'No fresh uploads yet',
                        message:
                            'When a teacher publishes content, it will land here first.',
                      )
                    else
                      ...uploads.map(
                        (assignment) => _UploadTile(assignment: assignment),
                      ),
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

class _StudentHero extends StatelessWidget {
  const _StudentHero({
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
            'Hello, $userName',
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

class _SubmissionTile extends StatelessWidget {
  const _SubmissionTile({
    required this.submission,
    required this.assignmentProvider,
  });

  final Map<String, dynamic> submission;
  final StudentAssignmentProvider assignmentProvider;

  String _formatDate(dynamic submittedAt) {
    if (submittedAt is! Timestamp) return 'Recently';
    final date = submittedAt.toDate();
    final difference = DateTime.now().difference(date);
    if (difference.inDays == 0) return 'Today';
    if (difference.inDays == 1) return 'Yesterday';
    if (difference.inDays < 7) return '${difference.inDays} days ago';
    return DateFormat('MMM dd').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final assignmentId = submission['assignmentId'] as String? ?? '';
    final score = submission['score'] as int?;
    final total = submission['totalQuestions'] as int?;
    final percentage = (submission['percentage'] as num?)?.toDouble();

    return FutureBuilder<Map<String, dynamic>?>(
      future: assignmentProvider.getAssignment(assignmentId),
      builder: (context, snapshot) {
        final assignment = snapshot.data;
        final title = assignment?['title'] as String? ?? 'Quiz';
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.tertiary.withValues(alpha: 0.24),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.verified_rounded, color: AppColors.primary),
          ),
          title: Text(title, style: Theme.of(context).textTheme.titleMedium),
          subtitle: Text(
            score != null && total != null
                ? '${_formatDate(submission['submittedAt'])} • $score/$total (${percentage?.toStringAsFixed(0) ?? 0}%)'
                : _formatDate(submission['submittedAt']),
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.mutedInk),
          ),
        );
      },
    );
  }
}

class _UploadTile extends StatelessWidget {
  const _UploadTile({required this.assignment});

  final Map<String, dynamic> assignment;

  @override
  Widget build(BuildContext context) {
    final type = assignment['assignmentType'] as String? ?? 'Resource';
    final icon = switch (type) {
      'Worksheet' => Icons.description_rounded,
      'Lesson' => Icons.play_lesson_rounded,
      _ => Icons.menu_book_rounded,
    };
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.secondary.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(icon, color: AppColors.secondary),
      ),
      title: Text(
        assignment['title'] as String? ?? 'Untitled resource',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      subtitle: Text(
        type,
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: AppColors.mutedInk),
      ),
    );
  }
}
