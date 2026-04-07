import 'package:flutter/material.dart';

import 'package:lms_project/features/teachers/teacher_ai_help_page.dart';
import 'package:lms_project/features/teachers/teacher_analytics_page.dart';
import 'package:lms_project/features/teachers/teacher_home_page.dart';
import 'package:lms_project/features/teachers/teacher_tasks_page.dart';
import 'package:lms_project/theme/app_theme.dart';

class TeacherBottomNavBar extends StatelessWidget {
  const TeacherBottomNavBar({super.key, required this.currentIndex});

  final int currentIndex;

  void _go(BuildContext context, int index) {
    Widget page;
    switch (index) {
      case 0:
        page = const TeacherHomePage();
        break;
      case 1:
        page = const TeacherAiHelpPage();
        break;
      case 2:
        page = const TeacherTasksPage();
        break;
      case 3:
      default:
        page = const TeacherAnalyticsPage();
        break;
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
            children: [
              _NavButton(
                label: 'Home',
                icon: Icons.dashboard_rounded,
                selected: currentIndex == 0,
                onTap: () => _go(context, 0),
              ),
              _NavButton(
                label: 'AI',
                icon: Icons.lightbulb_outline_rounded,
                selected: currentIndex == 1,
                onTap: () => _go(context, 1),
              ),
              _NavButton(
                label: 'Tasks',
                icon: Icons.fact_check_rounded,
                selected: currentIndex == 2,
                onTap: () => _go(context, 2),
              ),
              _NavButton(
                label: 'Analytics',
                icon: Icons.analytics_rounded,
                selected: currentIndex == 3,
                onTap: () => _go(context, 3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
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
              Icon(icon, color: selected ? Colors.white : Colors.white60),
              const SizedBox(height: 4),
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: selected ? Colors.white : Colors.white60,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
