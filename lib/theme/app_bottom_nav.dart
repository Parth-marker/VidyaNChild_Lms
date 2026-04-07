import 'package:flutter/material.dart';

import 'package:lms_project/features/student_home/home_menu_page.dart';
import 'package:lms_project/features/student_home/student_id_analytics_page.dart';
import 'package:lms_project/features/student_services/ai_study_assistant_page.dart';
import 'package:lms_project/features/student_services/digitized_assignments_page.dart';
import 'package:lms_project/features/student_services/math_puzzles_page.dart';
import 'package:lms_project/theme/app_theme.dart';

class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({super.key, required this.currentIndex});

  final int currentIndex;

  void _go(BuildContext context, int index) {
    Widget page;
    switch (index) {
      case 0:
        page = const HomeMenuPage();
        break;
      case 1:
        page = const StudentIdAnalyticsPage();
        break;
      case 2:
        page = const AIStudyAssistantPage();
        break;
      case 3:
        page = const DigitizedAssignmentsPage();
        break;
      case 4:
      default:
        page = const MathPuzzlesPage();
    }
    if (index == currentIndex) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionDuration: const Duration(milliseconds: 240),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _MinimalNavBar(
      currentIndex: currentIndex,
      items: const [
        _NavItemData(icon: Icons.home_rounded, label: 'Home'),
        _NavItemData(icon: Icons.query_stats_rounded, label: 'Progress'),
        _NavItemData(icon: Icons.auto_awesome_rounded, label: 'AI'),
        _NavItemData(icon: Icons.assignment_rounded, label: 'Tasks'),
        _NavItemData(icon: Icons.extension_rounded, label: 'Play'),
      ],
      onTap: (index) => _go(context, index),
    );
  }
}

class _MinimalNavBar extends StatelessWidget {
  const _MinimalNavBar({
    required this.currentIndex,
    required this.items,
    required this.onTap,
  });

  final int currentIndex;
  final List<_NavItemData> items;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.ink.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(28),
            boxShadow: const [
              BoxShadow(
                color: Color(0x22000000),
                blurRadius: 24,
                offset: Offset(0, 12),
              ),
            ],
          ),
          child: Row(
            children: List.generate(items.length, (index) {
              final item = items[index];
              final selected = index == currentIndex;
              return Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => onTap(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: selected
                          ? Colors.white.withValues(alpha: 0.12)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          item.icon,
                          color: selected ? Colors.white : Colors.white60,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.label,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: selected ? Colors.white : Colors.white60,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItemData {
  const _NavItemData({required this.icon, required this.label});

  final IconData icon;
  final String label;
}
