import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:lms_project/features/student_services/quiz_attempt_page.dart';
import 'package:lms_project/features/student_services/student_assignment_provider.dart';
import 'package:lms_project/theme/app_bottom_nav.dart';
import 'package:lms_project/theme/app_shell.dart';
import 'package:lms_project/theme/app_theme.dart';

Future<void> _openAssignmentUrl(BuildContext context, String url) async {
  final uri = Uri.parse(url);
  if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open link')),
      );
    }
  }
}

class DigitizedAssignmentsPage extends StatelessWidget {
  const DigitizedAssignmentsPage({super.key, this.expandAssignment});

  final String? expandAssignment;

  @override
  Widget build(BuildContext context) {
    final assignments = context.read<StudentAssignmentProvider>();

    return AppPageScaffold(
      title: 'Assignments',
      subtitle: 'Quizzes, worksheets, and lessons arranged with less clutter.',
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 3),
      child: StreamBuilder<List<Map<String, dynamic>>>(
        stream: assignments.getPublishedAssignments(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const AppSurfaceCard(
              child: Center(child: CircularProgressIndicator()),
            );
          }

          if (snapshot.hasError) {
            return AppEmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Unable to load assignments',
              message: '${snapshot.error}',
            );
          }

          final allAssignments = snapshot.data ?? [];
          if (allAssignments.isEmpty) {
            return const AppEmptyState(
              icon: Icons.assignment_late_rounded,
              title: 'No assignments for your grade & level',
              message:
                  'Teachers publish work by class standard and level. Open Progress to confirm your grade and level match your class, or check back later.',
            );
          }

          final quizzes = allAssignments
              .where((a) => a['assignmentType'] == 'Quiz')
              .toList();
          final worksheets = allAssignments
              .where((a) => a['assignmentType'] == 'Worksheet')
              .toList();
          final lessons = allAssignments
              .where((a) => a['assignmentType'] == 'Lesson')
              .toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (quizzes.isNotEmpty) ...[
                const AppSectionTitle('Quizzes'),
                const SizedBox(height: 10),
                ...quizzes.map(
                  (assignment) => _QuizCard(
                    assignment: assignment,
                    initiallyExpanded: expandAssignment == assignment['title'],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              if (worksheets.isNotEmpty) ...[
                const AppSectionTitle('Worksheets'),
                const SizedBox(height: 10),
                ...worksheets.map(
                  (assignment) => _WorksheetCard(
                    assignment: assignment,
                    initiallyExpanded: expandAssignment == assignment['title'],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              if (lessons.isNotEmpty) ...[
                const AppSectionTitle('Lessons'),
                const SizedBox(height: 10),
                ...lessons.map(
                  (assignment) => _LessonCard(
                    assignment: assignment,
                    initiallyExpanded: expandAssignment == assignment['title'],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _QuizCard extends StatefulWidget {
  const _QuizCard({required this.assignment, required this.initiallyExpanded});

  final Map<String, dynamic> assignment;
  final bool initiallyExpanded;

  @override
  State<_QuizCard> createState() => _QuizCardState();
}

class _QuizCardState extends State<_QuizCard> {
  bool expanded = false;
  Map<String, dynamic>? score;

  @override
  void initState() {
    super.initState();
    expanded = widget.initiallyExpanded;
    _loadScore();
  }

  Future<void> _loadScore() async {
    final provider = context.read<StudentAssignmentProvider>();
    final assignmentId = widget.assignment['id'] as String? ?? '';
    final result = await provider.getQuizScore(assignmentId);
    if (!mounted) return;
    setState(() => score = result);
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.assignment['title'] as String? ?? 'Quiz';
    final dueDate = _formatDate(widget.assignment['submissionDate']);
    final hasAttempted = score != null;
    return AppSurfaceCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: _leadingIcon(Icons.quiz_rounded, AppColors.primary),
            title: Text(title, style: Theme.of(context).textTheme.titleMedium),
            subtitle: Text(
              hasAttempted
                  ? 'Completed • ${score?['score'] ?? 0}/${score?['totalQuestions'] ?? 0}'
                  : 'Due $dueDate',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.mutedInk),
            ),
            trailing: Icon(
              expanded
                  ? Icons.keyboard_arrow_up_rounded
                  : Icons.keyboard_arrow_down_rounded,
            ),
            onTap: () => setState(() => expanded = !expanded),
          ),
          if (expanded) ...[
            const Divider(),
            if ((widget.assignment['message'] as String?)?.isNotEmpty ?? false)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Text(
                  widget.assignment['message'] as String,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: AppColors.mutedInk),
                ),
              ),
            ElevatedButton(
              onPressed: hasAttempted
                  ? null
                  : () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              QuizAttemptPage(assignment: widget.assignment),
                        ),
                      );
                      _loadScore();
                    },
              child: Text(hasAttempted ? 'Already submitted' : 'Start quiz'),
            ),
          ],
        ],
      ),
    );
  }
}

class _WorksheetCard extends StatefulWidget {
  const _WorksheetCard({
    required this.assignment,
    required this.initiallyExpanded,
  });

  final Map<String, dynamic> assignment;
  final bool initiallyExpanded;

  @override
  State<_WorksheetCard> createState() => _WorksheetCardState();
}

class _WorksheetCardState extends State<_WorksheetCard> {
  bool expanded = false;
  Map<String, dynamic>? submission;
  bool uploading = false;

  @override
  void initState() {
    super.initState();
    expanded = widget.initiallyExpanded;
    _loadSubmission();
  }

  Future<void> _loadSubmission() async {
    final provider = context.read<StudentAssignmentProvider>();
    final assignmentId = widget.assignment['id'] as String? ?? '';
    final result = await provider.getWorksheetSubmission(assignmentId);
    if (!mounted) return;
    setState(() => submission = result);
  }

  Future<void> _pickAndUpload() async {
    final provider = context.read<StudentAssignmentProvider>();
    final result = await FilePicker.platform.pickFiles(withData: false);
    if (result == null || result.files.single.path == null) return;

    setState(() => uploading = true);
    final assignmentId = widget.assignment['id'] as String? ?? '';
    final teacherId = widget.assignment['teacherId'] as String? ?? '';

    final uploaded = await provider.submitWorksheet(
      assignmentId: assignmentId,
      teacherId: teacherId,
      localPath: result.files.single.path!,
      fileName: result.files.single.name,
    );

    if (!mounted) return;
    setState(() => uploading = false);

    if (uploaded != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Worksheet submitted.')));
      _loadSubmission();
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(provider.error ?? 'Upload failed.')));
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.assignment['title'] as String? ?? 'Worksheet';
    final dueDate = _formatDate(widget.assignment['submissionDate']);
    final attachmentUrl = widget.assignment['attachmentUrl'] as String?;
    final attachmentName =
        widget.assignment['attachmentFileName'] as String? ?? 'Open material';
    return AppSurfaceCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: _leadingIcon(
              Icons.description_rounded,
              AppColors.secondary,
            ),
            title: Text(title, style: Theme.of(context).textTheme.titleMedium),
            subtitle: Text(
              submission == null ? 'Due $dueDate' : 'Submitted',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.mutedInk),
            ),
            trailing: Icon(
              expanded
                  ? Icons.keyboard_arrow_up_rounded
                  : Icons.keyboard_arrow_down_rounded,
            ),
            onTap: () => setState(() => expanded = !expanded),
          ),
          if (expanded) ...[
            const Divider(),
            if (attachmentUrl != null && attachmentUrl.trim().isNotEmpty) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: () => _openAssignmentUrl(context, attachmentUrl),
                  icon: const Icon(Icons.open_in_new_rounded, size: 20),
                  label: Text(attachmentName),
                ),
              ),
              const SizedBox(height: 12),
            ],
            if ((widget.assignment['message'] as String?)?.isNotEmpty ?? false)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Text(
                  widget.assignment['message'] as String,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: AppColors.mutedInk),
                ),
              ),
            if ((widget.assignment['content'] as String?)?.trim().isNotEmpty ??
                false)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Text(
                  widget.assignment['content'] as String,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: AppColors.mutedInk),
                ),
              ),
            ElevatedButton(
              onPressed: submission != null || uploading
                  ? null
                  : _pickAndUpload,
              child: Text(
                submission != null
                    ? 'Submitted'
                    : uploading
                    ? 'Uploading...'
                    : 'Upload completed worksheet',
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LessonCard extends StatefulWidget {
  const _LessonCard({
    required this.assignment,
    required this.initiallyExpanded,
  });

  final Map<String, dynamic> assignment;
  final bool initiallyExpanded;

  @override
  State<_LessonCard> createState() => _LessonCardState();
}

class _LessonCardState extends State<_LessonCard> {
  bool expanded = false;

  @override
  void initState() {
    super.initState();
    expanded = widget.initiallyExpanded;
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.assignment['title'] as String? ?? 'Lesson';
    final message = (widget.assignment['message'] as String?)?.trim() ?? '';
    final body = (widget.assignment['content'] as String?)?.trim() ?? '';
    final lessonText = message.isNotEmpty
        ? message
        : body.isNotEmpty
            ? body
            : '';
    final attachmentUrl = widget.assignment['attachmentUrl'] as String?;
    final attachmentName =
        widget.assignment['attachmentFileName'] as String? ?? 'Open material';
    return AppSurfaceCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: _leadingIcon(Icons.play_lesson_rounded, AppColors.primary),
            title: Text(title, style: Theme.of(context).textTheme.titleMedium),
            subtitle: Text(
              'Tap to read',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.mutedInk),
            ),
            trailing: Icon(
              expanded
                  ? Icons.keyboard_arrow_up_rounded
                  : Icons.keyboard_arrow_down_rounded,
            ),
            onTap: () => setState(() => expanded = !expanded),
          ),
          if (expanded) ...[
            const Divider(),
            if (attachmentUrl != null && attachmentUrl.trim().isNotEmpty) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: () => _openAssignmentUrl(context, attachmentUrl),
                  icon: const Icon(Icons.open_in_new_rounded, size: 20),
                  label: Text(attachmentName),
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (lessonText.isNotEmpty)
              Text(
                lessonText,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: AppColors.mutedInk),
              )
            else if (attachmentUrl == null || attachmentUrl.trim().isEmpty)
              Text(
                'No lesson notes yet.',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: AppColors.mutedInk),
              ),
          ],
        ],
      ),
    );
  }
}

Widget _leadingIcon(IconData icon, Color color) {
  return Container(
    width: 48,
    height: 48,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Icon(icon, color: color),
  );
}

String _formatDate(dynamic value) {
  if (value is! Timestamp) return 'soon';
  return DateFormat('MMM dd, yyyy').format(value.toDate());
}
