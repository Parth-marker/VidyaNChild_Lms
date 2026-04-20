import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:lms_project/features/teachers/widgets/submission_marks_bar_chart.dart';
import 'package:lms_project/theme/app_shell.dart';
import 'package:lms_project/theme/app_text_styles.dart';
import 'package:lms_project/theme/app_theme.dart';
import 'package:url_launcher/url_launcher.dart';

class WorksheetSubmissionsPage extends StatefulWidget {
  final String assignmentId;
  final String assignmentTitle;

  const WorksheetSubmissionsPage({
    super.key,
    required this.assignmentId,
    required this.assignmentTitle,
  });

  @override
  State<WorksheetSubmissionsPage> createState() =>
      _WorksheetSubmissionsPageState();
}

class _WorksheetSubmissionsPageState extends State<WorksheetSubmissionsPage> {
  final _db = FirebaseFirestore.instance;
  final Map<String, TextEditingController> _scoreControllers = {};

  @override
  void dispose() {
    for (final controller in _scoreControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _openFile(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open file')),
      );
    }
  }

  Future<void> _saveScore(String submissionId, String value) async {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return;

    final score = double.tryParse(trimmed);
    if (score == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid number for marks')),
      );
      return;
    }

    await _db.collection('submissions').doc(submissionId).update({
      'score': score,
      'markedAt': FieldValue.serverTimestamp(),
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Marks saved')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.pageGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          iconTheme: const IconThemeData(color: AppColors.ink),
          title: Text(
            'Submissions • ${widget.assignmentTitle}',
            style: AppTextStyles.h1Teal,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream: _db
              .collection('submissions')
              .where('assignmentId', isEqualTo: widget.assignmentId)
              .where('assignmentType', isEqualTo: 'Worksheet')
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Error loading submissions',
                    style: AppTextStyles.body,
                  ),
                ),
              );
            }

            final docs = snapshot.data?.docs ?? [];
            if (docs.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'No worksheet submissions yet.',
                    style: AppTextStyles.body.copyWith(color: AppColors.mutedInk),
                  ),
                ),
              );
            }

            final scores = docs
                .map((d) => (d.data() as Map<String, dynamic>)['score'])
                .whereType<num>()
                .map((n) => n.toDouble())
                .toList();

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (scores.isNotEmpty) ...[
                    AppSurfaceCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Marks overview',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 160,
                            child: SubmissionMarksBarChart(values: scores),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  AppSurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Student submissions',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Enter marks manually and tap Save for each student.',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.mutedInk,
                              ),
                        ),
                        const SizedBox(height: 12),
                        ...docs.map((doc) {
                          final data =
                              doc.data() as Map<String, dynamic>? ?? {};
                          final submissionId = doc.id;
                          final studentId = data['studentId'] as String? ?? '';
                          final fileName = data['fileName'] as String? ?? 'File';
                          final fileUrl = data['fileUrl'] as String?;
                          final status = data['status'] as String? ?? 'submitted';
                          final scoreValue = data['score'] as num?;

                          final controller = _scoreControllers.putIfAbsent(
                            submissionId,
                            () => TextEditingController(
                              text: scoreValue != null
                                  ? scoreValue.toString()
                                  : '',
                            ),
                          );

                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: _SubmissionTile(
                              studentId: studentId,
                              fileName: fileName,
                              fileUrl: fileUrl,
                              status: status,
                              scoreController: controller,
                              onOpenFile: fileUrl != null
                                  ? () => _openFile(fileUrl)
                                  : null,
                              onSaveScore: () =>
                                  _saveScore(submissionId, controller.text),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SubmissionTile extends StatelessWidget {
  final String studentId;
  final String fileName;
  final String? fileUrl;
  final String status;
  final TextEditingController scoreController;
  final VoidCallback? onOpenFile;
  final VoidCallback onSaveScore;

  const _SubmissionTile({
    required this.studentId,
    required this.fileName,
    required this.fileUrl,
    required this.status,
    required this.scoreController,
    required this.onOpenFile,
    required this.onSaveScore,
  });

  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instance;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.primary.withValues(alpha: 0.12),
            child: Icon(Icons.person_rounded, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StreamBuilder<DocumentSnapshot>(
                  stream: db.collection('users').doc(studentId).snapshots(),
                  builder: (context, snapshot) {
                    String name = 'Student';
                    if (snapshot.hasData &&
                        snapshot.data != null &&
                        snapshot.data!.exists) {
                      final data =
                          snapshot.data!.data() as Map<String, dynamic>?;
                      name = data?['name'] as String? ?? 'Student';
                    }
                    return Text(
                      name,
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: status == 'submitted'
                            ? AppColors.success.withValues(alpha: 0.12)
                            : AppColors.warning.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        status == 'submitted' ? 'Submitted' : status,
                        style: AppTextStyles.body.copyWith(
                          fontSize: 11,
                          color: status == 'submitted'
                              ? AppColors.success
                              : AppColors.warning,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        fileName,
                        style: AppTextStyles.body.copyWith(
                          fontSize: 12,
                          color: AppColors.ink,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (fileUrl != null) ...[
                      IconButton(
                        icon: const Icon(Icons.open_in_new_rounded, size: 20),
                        onPressed: onOpenFile,
                        tooltip: 'Open file',
                        color: AppColors.primary,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    SizedBox(
                      width: 100,
                      child: TextField(
                        controller: scoreController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Marks',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: onSaveScore,
                      child: Text(
                        'Save',
                        style: AppTextStyles.buttonPrimary.copyWith(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
