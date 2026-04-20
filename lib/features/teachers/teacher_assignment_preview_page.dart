import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:lms_project/features/shared/academic_constants.dart';
import 'package:lms_project/features/teachers/worksheet_submissions_page.dart';
import 'package:lms_project/theme/app_shell.dart';
import 'package:lms_project/theme/app_theme.dart';

/// Read-only view aligned with how students see worksheets and lessons.
class TeacherAssignmentPreviewPage extends StatelessWidget {
  const TeacherAssignmentPreviewPage({
    super.key,
    required this.assignmentId,
    required this.initial,
  });

  final String assignmentId;
  final Map<String, dynamic> initial;

  static String _formatDue(dynamic value) {
    if (value is! Timestamp) return 'No due date';
    return DateFormat('MMM dd, yyyy').format(value.toDate());
  }

  Future<void> _openUrl(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open link')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.pageGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Assignment preview'),
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          foregroundColor: AppColors.ink,
        ),
        body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('assignments')
              .doc(assignmentId)
              .snapshots(),
          builder: (context, snap) {
            final data = snap.data?.data();
            final assignment = data == null
                ? Map<String, dynamic>.from(initial)
                : {...data, 'id': assignmentId};

            final type = assignment['assignmentType'] as String? ?? 'Worksheet';
            final title = assignment['title'] as String? ?? 'Assignment';
            final message = assignment['message'] as String? ?? '';
            final content = assignment['content'] as String? ?? '';
            final attachmentUrl = assignment['attachmentUrl'] as String?;
            final attachmentName =
                assignment['attachmentFileName'] as String? ?? 'Open file';
            final status = assignment['status'] as String? ?? '';

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                if (status == 'draft')
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Material(
                      color: AppColors.warning.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.edit_note_rounded, color: AppColors.warning),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Draft — students only see published work.',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppColors.ink,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                AppSurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Chip(
                            label: Text(type),
                            visualDensity: VisualDensity.compact,
                            backgroundColor:
                                AppColors.primary.withValues(alpha: 0.12),
                            side: BorderSide.none,
                          ),
                          if (type == 'Worksheet')
                            Chip(
                              label: Text(
                                'Due ${_formatDue(assignment['submissionDate'])}',
                              ),
                              visualDensity: VisualDensity.compact,
                              backgroundColor:
                                  AppColors.secondary.withValues(alpha: 0.14),
                              side: BorderSide.none,
                            ),
                          Chip(
                            label: Text(
                              assignment['gradeStandard'] as String? ??
                                  AcademicConstants.defaultGrade,
                            ),
                            visualDensity: VisualDensity.compact,
                            backgroundColor:
                                AppColors.tertiary.withValues(alpha: 0.22),
                            side: BorderSide.none,
                          ),
                          Chip(
                            label: Text(
                              assignment['level'] as String? ??
                                  AcademicConstants.defaultLevel,
                            ),
                            visualDensity: VisualDensity.compact,
                            backgroundColor:
                                AppColors.accent.withValues(alpha: 0.14),
                            side: BorderSide.none,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (message.isNotEmpty) ...[
                        Text(
                          'Message',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          message,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppColors.mutedInk,
                              ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      if (content.isNotEmpty) ...[
                        Text(
                          type == 'Lesson' ? 'Lesson' : 'Instructions',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          content,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppColors.mutedInk,
                              ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      if (attachmentUrl != null && attachmentUrl.isNotEmpty) ...[
                        Text(
                          'Teacher file',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () => _openUrl(context, attachmentUrl),
                          icon: const Icon(Icons.open_in_new_rounded, size: 20),
                          label: Text(attachmentName),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Students tap the same control on their Assignments page.',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.mutedInk,
                              ),
                        ),
                      ],
                      if (message.isEmpty &&
                          content.isEmpty &&
                          (attachmentUrl == null || attachmentUrl.isEmpty))
                        Text(
                          'No visible content yet. Add text or upload a file.',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppColors.mutedInk,
                              ),
                        ),
                    ],
                  ),
                ),
                if (type == 'Worksheet' && status == 'published') ...[
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => WorksheetSubmissionsPage(
                            assignmentId: assignmentId,
                            assignmentTitle: title,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.rate_review_outlined),
                    label: const Text('View submissions & marks'),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
