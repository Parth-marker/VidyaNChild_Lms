import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:lms_project/features/teachers/teacher_bottom_nav.dart';
import 'package:lms_project/features/teachers/teacher_provider.dart';
import 'package:lms_project/features/teachers/widgets/assignment_form_dialog.dart';
import 'package:lms_project/features/teachers/worksheet_submissions_page.dart';
import 'package:lms_project/theme/app_shell.dart';
import 'package:lms_project/theme/app_theme.dart';

class TeacherTasksPage extends StatefulWidget {
  const TeacherTasksPage({super.key});

  @override
  State<TeacherTasksPage> createState() => _TeacherTasksPageState();
}

class _TeacherTasksPageState extends State<TeacherTasksPage> {
  @override
  void initState() {
    super.initState();
    context.read<TeacherProvider>().loadDashboard();
  }

  Future<void> _showCreateDialog() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => const AssignmentFormDialog(),
    );
    if (result == null || !mounted) return;

    final teacher = context.read<TeacherProvider>();
    final assignmentId = await teacher.createAssignment(result);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          assignmentId != null
              ? (result['publish'] == true
                    ? 'Assignment published.'
                    : 'Draft saved.')
              : 'Failed to create assignment.',
        ),
      ),
    );
  }

  Future<void> _showEditDialog(Map<String, dynamic> assignment) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AssignmentFormDialog(assignment: assignment),
    );
    if (result == null || !mounted) return;

    final teacher = context.read<TeacherProvider>();
    final assignmentId = assignment['id'] as String? ?? '';
    final success = await teacher.updateAssignment(assignmentId, result);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? (result['publish'] == true
                    ? 'Assignment published.'
                    : 'Draft updated.')
              : 'Failed to update assignment.',
        ),
      ),
    );
  }

  Future<void> _deleteAssignment(String assignmentId, String label) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete $label'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;
    final teacher = context.read<TeacherProvider>();
    final success = await teacher.deleteAssignment(assignmentId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(success ? '$label deleted.' : 'Delete failed.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final teacher = context.watch<TeacherProvider>();

    return AppPageScaffold(
      title: 'Task Studio',
      subtitle:
          'Create, edit, publish, and review class work from one surface.',
      bottomNavigationBar: const TeacherBottomNavBar(currentIndex: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSurfaceCard(
            margin: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppSectionTitle('Create something new'),
                const SizedBox(height: 8),
                Text(
                  'Start a worksheet, quiz, or lesson with the redesigned assignment dialog.',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: AppColors.mutedInk),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: teacher.saving ? null : _showCreateDialog,
                  child: Text(
                    teacher.saving ? 'Saving...' : 'Create assignment',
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
                const AppSectionTitle('Drafts'),
                const SizedBox(height: 10),
                if (teacher.drafts.isEmpty)
                  const AppEmptyState(
                    icon: Icons.edit_note_rounded,
                    title: 'No drafts in progress',
                    message: 'New drafts will show up here for quick editing.',
                  )
                else
                  ...teacher.drafts.map(
                    (draft) => _TaskTile(
                      title: draft['title'] as String? ?? 'Untitled draft',
                      subtitle: draft['assignmentType'] as String? ?? 'Draft',
                      icon: Icons.edit_note_rounded,
                      accent: AppColors.secondary,
                      onTap: () => _showEditDialog(draft),
                      onDelete: () => _deleteAssignment(
                        draft['id'] as String? ?? '',
                        'draft',
                      ),
                    ),
                  ),
              ],
            ),
          ),
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: teacher.completionStats(),
            builder: (context, snapshot) {
              final published = (snapshot.data ?? [])
                  .where((item) => item['status'] == 'published')
                  .toList();
              return AppSurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppSectionTitle('Published work'),
                    const SizedBox(height: 10),
                    if (published.isEmpty)
                      const AppEmptyState(
                        icon: Icons.assignment_rounded,
                        title: 'Nothing published yet',
                        message:
                            'Once work goes live, it will be listed here with quick actions.',
                      )
                    else
                      ...published.map(
                        (assignment) => _TaskTile(
                          title: assignment['title'] as String? ?? 'Assignment',
                          subtitle:
                              assignment['assignmentType'] as String? ??
                              'Published',
                          icon: Icons.assignment_turned_in_rounded,
                          accent: AppColors.primary,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => WorksheetSubmissionsPage(
                                  assignmentId:
                                      assignment['id'] as String? ?? '',
                                  assignmentTitle:
                                      assignment['title'] as String? ??
                                      'Assignment',
                                ),
                              ),
                            );
                          },
                          onDelete: () => _deleteAssignment(
                            assignment['id'] as String? ?? '',
                            'assignment',
                          ),
                        ),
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

class _TaskTile extends StatelessWidget {
  const _TaskTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.onTap,
    required this.onDelete,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(icon, color: accent),
      ),
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      subtitle: Text(
        subtitle,
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: AppColors.mutedInk),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: onTap,
            icon: const Icon(Icons.chevron_right_rounded),
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
    );
  }
}
