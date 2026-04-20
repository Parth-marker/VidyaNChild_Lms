import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:lms_project/features/shared/academic_constants.dart';
import 'package:lms_project/features/teachers/teacher_assignment_preview_page.dart';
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

  Future<void> _commitAssignmentResult(
    Map<String, dynamic> result, {
    String? existingAssignmentId,
  }) async {
    final teacher = context.read<TeacherProvider>();
    final localPath = result['localAttachmentPath'] as String?;
    final bytes = result['pickedFileBytes'] as Uint8List?;
    final fileName = result['attachmentLocalName'] as String?;
    final mode = result['contentMode'] as String? ?? 'text';
    final removeAttachment = result['removeAttachment'] == true;

    final clean = TeacherProvider.sanitizeAssignmentPayload(
      Map<String, dynamic>.from(result),
    );

    String? assignmentId;

    if (existingAssignmentId != null) {
      final ok = await teacher.updateAssignment(existingAssignmentId, clean);
      if (!ok) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to update assignment.')),
        );
        return;
      }
      assignmentId = existingAssignmentId;
      if (removeAttachment) {
        await teacher.removeAssignmentAttachments(assignmentId);
      }
    } else {
      assignmentId = await teacher.createAssignment(clean);
      if (assignmentId == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to create assignment.')),
        );
        return;
      }
    }

    if (mode == 'upload' &&
        fileName != null &&
        (localPath != null || bytes != null)) {
      final url = await teacher.uploadAssignmentMaterial(
        assignmentId: assignmentId,
        fileName: fileName,
        localPath: localPath,
        fileBytes: bytes,
      );
      if (url != null) {
        await teacher.updateAssignment(assignmentId, {
          'attachmentUrl': url,
          'attachmentFileName': fileName,
        });
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Assignment saved, but the file upload failed. You can edit and retry.',
            ),
          ),
        );
      }
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result['publish'] == true
              ? 'Assignment published.'
              : existingAssignmentId != null
                  ? 'Draft updated.'
                  : 'Draft saved.',
        ),
      ),
    );
  }

  Future<void> _showCreateDialog() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => const AssignmentFormDialog(),
    );
    if (result == null || !mounted) return;
    await _commitAssignmentResult(result);
  }

  Future<void> _showEditDialog(Map<String, dynamic> assignment) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AssignmentFormDialog(assignment: assignment),
    );
    if (result == null || !mounted) return;

    final assignmentId = assignment['id'] as String? ?? '';
    await _commitAssignmentResult(result, existingAssignmentId: assignmentId);
  }

  void _openPreview(Map<String, dynamic> assignment) {
    final id = assignment['id'] as String? ?? '';
    if (id.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TeacherAssignmentPreviewPage(
          assignmentId: id,
          initial: assignment,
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
                  'Start a worksheet or lesson. Choose text instructions or upload a file for students.',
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
                      onPreview: () => _openPreview(draft),
                      onEdit: () => _showEditDialog(draft),
                      onSubmissions: null,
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
                      ...AcademicConstants.levels.map((levelLabel) {
                        final items = published
                            .where(
                              (a) =>
                                  (a['level'] as String? ??
                                      AcademicConstants.defaultLevel) ==
                                  levelLabel,
                            )
                            .toList();
                        return Theme(
                          data: Theme.of(context).copyWith(
                            dividerColor: Colors.transparent,
                          ),
                          child: ExpansionTile(
                            key: PageStorageKey<String>('level_$levelLabel'),
                            tilePadding: EdgeInsets.zero,
                            childrenPadding: const EdgeInsets.only(bottom: 4),
                            title: Text(
                              '$levelLabel (${items.length})',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            subtitle: Text(
                              'Grade-tagged items stay visible in each band.',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: AppColors.mutedInk),
                            ),
                            children: [
                              if (items.isEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Text(
                                    'No published assignments for $levelLabel yet.',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(color: AppColors.mutedInk),
                                  ),
                                )
                              else
                                ...items.map(
                                  (assignment) => _TaskTile(
                                    title: assignment['title'] as String? ??
                                        'Assignment',
                                    subtitle:
                                        '${assignment['assignmentType'] as String? ?? 'Work'} • ${assignment['gradeStandard'] as String? ?? AcademicConstants.defaultGrade}',
                                    icon: Icons.assignment_turned_in_rounded,
                                    accent: AppColors.primary,
                                    onPreview: () => _openPreview(assignment),
                                    onEdit: () => _showEditDialog(assignment),
                                    onSubmissions:
                                        assignment['assignmentType'] ==
                                                'Worksheet'
                                            ? () {
                                                Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                        WorksheetSubmissionsPage(
                                                      assignmentId:
                                                          assignment['id']
                                                              as String? ??
                                                          '',
                                                      assignmentTitle:
                                                          assignment['title']
                                                              as String? ??
                                                          'Assignment',
                                                    ),
                                                  ),
                                                );
                                              }
                                            : null,
                                    onDelete: () => _deleteAssignment(
                                      assignment['id'] as String? ?? '',
                                      'assignment',
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      }),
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
    required this.onPreview,
    required this.onEdit,
    this.onSubmissions,
    required this.onDelete,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final VoidCallback onPreview;
  final VoidCallback onEdit;
  final VoidCallback? onSubmissions;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onPreview,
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
            tooltip: 'Edit',
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined),
          ),
          if (onSubmissions != null)
            IconButton(
              tooltip: 'Submissions',
              onPressed: onSubmissions,
              icon: const Icon(Icons.rate_review_outlined),
            ),
          IconButton(
            tooltip: 'Delete',
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
    );
  }
}
