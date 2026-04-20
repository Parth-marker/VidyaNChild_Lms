import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lms_project/features/shared/academic_constants.dart';
import 'package:lms_project/theme/app_shell.dart';
import 'package:lms_project/theme/app_text_styles.dart';
import 'package:lms_project/theme/app_theme.dart';

/// [contentMode] `'text'` | `'upload'` — upload stores file after save via [TeacherProvider].
class AssignmentFormDialog extends StatefulWidget {
  final Map<String, dynamic>? assignment;
  const AssignmentFormDialog({super.key, this.assignment});

  @override
  State<AssignmentFormDialog> createState() => _AssignmentFormDialogState();
}

class _AssignmentFormDialogState extends State<AssignmentFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _messageController;
  late TextEditingController _contentController;
  late TextEditingController _submissionDateController;

  String _assignmentType = 'Worksheet';
  /// `'text'` shows message + content; `'upload'` shows file picker only.
  String _contentMode = 'text';
  String _level = AcademicConstants.defaultLevel;
  String _gradeStandard = AcademicConstants.defaultGrade;
  DateTime? _submissionDate;

  String? _pickedLocalPath;
  Uint8List? _pickedBytes;
  String? _pickedDisplayName;
  bool _initialHadAttachment = false;

  bool get isEditing => widget.assignment != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.assignment?['title'] ?? '',
    );
    _messageController = TextEditingController(
      text: widget.assignment?['message'] ?? '',
    );
    _assignmentType = widget.assignment?['assignmentType'] ?? 'Worksheet';
    if (_assignmentType == 'Quiz') _assignmentType = 'Worksheet';
    _contentController = TextEditingController(
      text: widget.assignment?['content'] ?? '',
    );

    final existingUrl = widget.assignment?['attachmentUrl'] as String?;
    _initialHadAttachment =
        existingUrl != null && existingUrl.trim().isNotEmpty;
    _contentMode = widget.assignment?['contentMode'] as String? ??
        (_initialHadAttachment ? 'upload' : 'text');
    _level = widget.assignment?['level'] as String? ?? AcademicConstants.defaultLevel;
    if (!AcademicConstants.levels.contains(_level)) {
      _level = AcademicConstants.defaultLevel;
    }
    _gradeStandard = widget.assignment?['gradeStandard'] as String? ??
        AcademicConstants.defaultGrade;
    if (!AcademicConstants.grades.contains(_gradeStandard)) {
      _gradeStandard = AcademicConstants.defaultGrade;
    }

    if (widget.assignment?['submissionDate'] != null) {
      final submissionDateValue = widget.assignment!['submissionDate'];
      if (submissionDateValue is Timestamp) {
        _submissionDate = submissionDateValue.toDate();
        _submissionDateController = TextEditingController(
          text: DateFormat('yyyy-MM-dd').format(_submissionDate!),
        );
      } else if (submissionDateValue is DateTime) {
        _submissionDate = submissionDateValue;
        _submissionDateController = TextEditingController(
          text: DateFormat('yyyy-MM-dd').format(_submissionDate!),
        );
      } else {
        _submissionDateController = TextEditingController();
      }
    } else {
      _submissionDateController = TextEditingController();
    }

    if (_initialHadAttachment) {
      _pickedDisplayName =
          widget.assignment?['attachmentFileName'] as String? ??
              'Current file';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _messageController.dispose();
    _contentController.dispose();
    _submissionDateController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate:
          _submissionDate ?? DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _submissionDate = picked;
        _submissionDateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;
    final f = result.files.single;
    setState(() {
      _pickedLocalPath = f.path;
      _pickedBytes = f.bytes;
      _pickedDisplayName = f.name;
    });
  }

  void _clearPickedFile() {
    setState(() {
      _pickedLocalPath = null;
      _pickedBytes = null;
      if (_initialHadAttachment &&
          widget.assignment?['attachmentFileName'] != null) {
        _pickedDisplayName =
            widget.assignment!['attachmentFileName'] as String? ??
                'Current file';
      } else {
        _pickedDisplayName = null;
      }
    });
  }

  void _submit({required bool publish}) {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_contentMode == 'text') {
      if (_contentController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter assignment content')),
        );
        return;
      }
    } else {
      final hasNewFile =
          (_pickedLocalPath != null && _pickedLocalPath!.isNotEmpty) ||
              (_pickedBytes != null && _pickedBytes!.isNotEmpty);
      if (!hasNewFile && !_initialHadAttachment) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please choose a file to upload')),
        );
        return;
      }
    }

    if (_assignmentType == 'Worksheet' && _submissionDate == null && publish) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select a submission date for $_assignmentType'),
        ),
      );
      return;
    }

    final hasNewFile =
        (_pickedLocalPath != null && _pickedLocalPath!.isNotEmpty) ||
            (_pickedBytes != null && _pickedBytes!.isNotEmpty);

    final removeAttachment =
        _contentMode == 'text' && _initialHadAttachment && isEditing;

    Navigator.of(context).pop({
      'title': _nameController.text.trim(),
      'message': _contentMode == 'text' ? _messageController.text.trim() : '',
      'content':
          _contentMode == 'text' ? _contentController.text.trim() : '',
      'assignmentType': _assignmentType,
      'contentMode': _contentMode,
      'level': _level,
      'gradeStandard': _gradeStandard,
      'submissionDate': _submissionDate,
      'status': publish ? 'published' : 'draft',
      'publish': publish,
      if (_contentMode == 'upload' && hasNewFile) ...{
        'localAttachmentPath': _pickedLocalPath,
        'attachmentLocalName': _pickedDisplayName ?? 'file',
        if (_pickedBytes != null) 'pickedFileBytes': _pickedBytes,
      },
      'removeAttachment': removeAttachment,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 640, maxWidth: 520),
        child: AppSurfaceCard(
          padding: EdgeInsets.zero,
          margin: EdgeInsets.zero,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 8, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        isEditing ? 'Edit Assignment' : 'Create Assignment',
                        style: AppTextStyles.h1Teal.copyWith(fontSize: 20),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      color: AppColors.mutedInk,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Assignment name *',
                            hintText: 'Enter assignment name',
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter assignment name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Assignment type *',
                          style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: ChoiceChip(
                                label: const Text('Worksheet'),
                                selected: _assignmentType == 'Worksheet',
                                onSelected: (selected) {
                                  if (selected) {
                                    setState(() => _assignmentType = 'Worksheet');
                                  }
                                },
                                selectedColor:
                                    AppColors.primary.withValues(alpha: 0.2),
                                checkmarkColor: AppColors.primary,
                                labelStyle: TextStyle(
                                  color: _assignmentType == 'Worksheet'
                                      ? AppColors.primary
                                      : AppColors.ink,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ChoiceChip(
                                label: const Text('Lesson'),
                                selected: _assignmentType == 'Lesson',
                                onSelected: (selected) {
                                  if (selected) {
                                    setState(() {
                                      _assignmentType = 'Lesson';
                                      _submissionDate = null;
                                      _submissionDateController.clear();
                                    });
                                  }
                                },
                                selectedColor:
                                    AppColors.secondary.withValues(alpha: 0.22),
                                checkmarkColor: AppColors.secondary,
                                labelStyle: TextStyle(
                                  color: _assignmentType == 'Lesson'
                                      ? AppColors.secondary
                                      : AppColors.ink,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Level *',
                          style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: AcademicConstants.levels
                              .map(
                                (lv) => ChoiceChip(
                                  label: Text(lv),
                                  selected: _level == lv,
                                  onSelected: (sel) {
                                    if (sel) setState(() => _level = lv);
                                  },
                                  selectedColor:
                                      AppColors.primary.withValues(alpha: 0.2),
                                  checkmarkColor: AppColors.primary,
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Class standard *',
                          style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: AcademicConstants.grades
                              .map(
                                (g) => ChoiceChip(
                                  label: Text(g),
                                  selected: _gradeStandard == g,
                                  onSelected: (sel) {
                                    if (sel) {
                                      setState(() => _gradeStandard = g);
                                    }
                                  },
                                  selectedColor: AppColors.secondary
                                      .withValues(alpha: 0.22),
                                  checkmarkColor: AppColors.secondary,
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Content delivery *',
                          style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: ChoiceChip(
                                label: const Text('Text'),
                                selected: _contentMode == 'text',
                                onSelected: (selected) {
                                  if (selected) {
                                    setState(() => _contentMode = 'text');
                                  }
                                },
                                selectedColor:
                                    AppColors.primary.withValues(alpha: 0.2),
                                checkmarkColor: AppColors.primary,
                                labelStyle: TextStyle(
                                  color: _contentMode == 'text'
                                      ? AppColors.primary
                                      : AppColors.ink,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ChoiceChip(
                                label: const Text('Upload'),
                                selected: _contentMode == 'upload',
                                onSelected: (selected) {
                                  if (selected) {
                                    setState(() => _contentMode = 'upload');
                                  }
                                },
                                selectedColor:
                                    AppColors.accent.withValues(alpha: 0.18),
                                checkmarkColor: AppColors.accent,
                                labelStyle: TextStyle(
                                  color: _contentMode == 'upload'
                                      ? AppColors.accent
                                      : AppColors.ink,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _contentMode == 'text'
                              ? 'Write instructions and content in the fields below.'
                              : 'Students will open your uploaded file (PDF, doc, etc.).',
                          style: AppTextStyles.body.copyWith(
                            fontSize: 13,
                            color: AppColors.mutedInk,
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (_assignmentType == 'Worksheet') ...[
                          TextFormField(
                            controller: _submissionDateController,
                            readOnly: true,
                            onTap: () => _selectDate(context),
                            decoration: const InputDecoration(
                              labelText: 'Submission date *',
                              hintText: 'Select submission date',
                              suffixIcon: Icon(Icons.calendar_today_rounded),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        if (_contentMode == 'text') ...[
                          TextFormField(
                            controller: _messageController,
                            decoration: const InputDecoration(
                              labelText: 'Message',
                              hintText: 'Short note for students (optional)',
                            ),
                            maxLines: 3,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _contentController,
                            decoration: const InputDecoration(
                              labelText: 'Content *',
                              hintText: 'Instructions, questions, or lesson text',
                            ),
                            maxLines: 6,
                            validator: (value) {
                              if (_contentMode != 'text') return null;
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter assignment content';
                              }
                              return null;
                            },
                          ),
                        ] else ...[
                          OutlinedButton.icon(
                            onPressed: _pickFile,
                            icon: const Icon(Icons.upload_file_rounded),
                            label: Text(
                              _pickedDisplayName == null
                                  ? 'Choose file'
                                  : 'Change file',
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              padding: const EdgeInsets.symmetric(
                                vertical: 14,
                                horizontal: 16,
                              ),
                              side: const BorderSide(color: AppColors.line),
                            ),
                          ),
                          if (_pickedDisplayName != null) ...[
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Icon(
                                  Icons.attach_file_rounded,
                                  size: 18,
                                  color: AppColors.mutedInk,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _pickedDisplayName!,
                                    style: AppTextStyles.body.copyWith(
                                      fontSize: 14,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (_pickedLocalPath != null ||
                                    _pickedBytes != null)
                                  TextButton(
                                    onPressed: _clearPickedFile,
                                    child: const Text('Remove'),
                                  ),
                              ],
                            ),
                          ],
                        ],
                        const SizedBox(height: 22),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => _submit(publish: false),
                                child: Text(
                                  'Save as draft',
                                  style: AppTextStyles.body.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: ElevatedButton(
                                onPressed: () => _submit(publish: true),
                                child: Text(
                                  'Publish',
                                  style: AppTextStyles.buttonPrimary.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
