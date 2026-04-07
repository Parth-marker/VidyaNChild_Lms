import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:lms_project/features/teachers/teacher_search_provider.dart';
import 'package:lms_project/features/teachers/teacher_tasks_page.dart';
import 'package:lms_project/theme/app_shell.dart';
import 'package:lms_project/theme/app_theme.dart';

class TeacherSearchResultsPage extends StatefulWidget {
  const TeacherSearchResultsPage({super.key});

  @override
  State<TeacherSearchResultsPage> createState() =>
      _TeacherSearchResultsPageState();
}

class _TeacherSearchResultsPageState extends State<TeacherSearchResultsPage> {
  late final TextEditingController controller;

  @override
  void initState() {
    super.initState();
    final search = context.read<TeacherSearchProvider>();
    controller = TextEditingController(text: search.query);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final search = context.watch<TeacherSearchProvider>();

    return AppPageScaffold(
      title: 'Search',
      subtitle: 'Find drafts, assignments, and classroom resources.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSearchPrompt(
            hintText: 'Search by title, status, or upload',
            controller: controller,
            onChanged: search.updateQuery,
          ),
          const SizedBox(height: 16),
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: search.results,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const AppSurfaceCard(
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final docs = snapshot.data ?? [];
              if (docs.isEmpty) {
                return const AppEmptyState(
                  icon: Icons.search_rounded,
                  title: 'No results found',
                  message:
                      'Try assignment titles, draft names, or upload labels.',
                );
              }

              return AppSurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: docs
                      .map(
                        (doc) => _SearchTile(
                          title: doc['title'] as String? ?? 'Result',
                          subtitle:
                              (doc['status'] ??
                                      doc['subtitle'] ??
                                      doc['type'] ??
                                      '')
                                  .toString(),
                          category:
                              (doc['category'] as String?) ?? 'assignment',
                        ),
                      )
                      .toList(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SearchTile extends StatelessWidget {
  const _SearchTile({
    required this.title,
    required this.subtitle,
    required this.category,
  });

  final String title;
  final String subtitle;
  final String category;

  @override
  Widget build(BuildContext context) {
    final icon = switch (category) {
      'draft' => Icons.edit_note_rounded,
      'upload' => Icons.upload_file_rounded,
      _ => Icons.assignment_rounded,
    };
    final color = switch (category) {
      'draft' => AppColors.secondary,
      'upload' => AppColors.tertiary,
      _ => AppColors.primary,
    };

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(icon, color: color),
      ),
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      subtitle: Text(
        subtitle,
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: AppColors.mutedInk),
      ),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () {
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const TeacherTasksPage()));
      },
    );
  }
}
