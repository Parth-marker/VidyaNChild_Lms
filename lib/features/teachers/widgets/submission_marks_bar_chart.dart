import 'package:flutter/material.dart';
import 'package:lms_project/theme/app_text_styles.dart';
import 'package:lms_project/theme/app_theme.dart';

/// Horizontal bar chart for numeric marks (worksheet grading, analytics).
class SubmissionMarksBarChart extends StatelessWidget {
  const SubmissionMarksBarChart({
    super.key,
    required this.values,
    this.maxHeight = 120,
  });

  final List<double> values;
  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) {
      return Center(
        child: Text(
          'No marks recorded yet',
          style: AppTextStyles.body.copyWith(color: AppColors.mutedInk),
        ),
      );
    }

    final maxValue = values.fold<double>(
      0,
      (prev, element) => element > prev ? element : prev,
    );
    final effectiveMax = maxValue > 0 ? maxValue : 10.0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (int i = 0; i < values.length; i++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    values[i].toStringAsFixed(1),
                    style: AppTextStyles.body.copyWith(
                      fontSize: 10,
                      color: AppColors.mutedInk,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: maxHeight *
                        (values[i] / effectiveMax).clamp(0.0, 1.0),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
