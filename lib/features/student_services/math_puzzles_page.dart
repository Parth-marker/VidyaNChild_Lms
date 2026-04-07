import 'package:flutter/material.dart';

import 'package:lms_project/features/games/number_sequence_intro_page.dart';
import 'package:lms_project/features/games/quiz_storage.dart';
import 'package:lms_project/features/games/quick_math_challenge_page.dart';
import 'package:lms_project/theme/app_bottom_nav.dart';
import 'package:lms_project/theme/app_shell.dart';
import 'package:lms_project/theme/app_theme.dart';

class MathPuzzlesPage extends StatefulWidget {
  const MathPuzzlesPage({super.key});

  @override
  State<MathPuzzlesPage> createState() => _MathPuzzlesPageState();
}

class _MathPuzzlesPageState extends State<MathPuzzlesPage> {
  int? bestScore;
  String? bestBadge;
  int? seqBestScore;
  String? seqBestBadge;

  @override
  void initState() {
    super.initState();
    _loadBestResult();
  }

  Future<void> _loadBestResult() async {
    final score = await QuizStorage.getBestScore();
    final badge = await QuizStorage.getBestBadge();
    final seqScore = await QuizStorage.getSequenceBestScore();
    final seqBadge = await QuizStorage.getSequenceBestBadge();
    if (!mounted) return;
    setState(() {
      bestScore = score;
      bestBadge = badge;
      seqBestScore = seqScore;
      seqBestBadge = seqBadge;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppPageScaffold(
      title: 'Puzzles',
      subtitle: 'Practice in short bursts with cleaner game cards.',
      bottomNavigationBar: const AppBottomNavBar(currentIndex: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppSurfaceCard(
            margin: EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppSectionTitle('Play to reinforce'),
                SizedBox(height: 8),
                Text(
                  'Quick challenge modes for fluency, pattern spotting, and confidence building.',
                ),
              ],
            ),
          ),
          _PuzzleCard(
            title: 'Math Blitz',
            description:
                'Fast arithmetic rounds built for energy and accuracy.',
            icon: Icons.flash_on_rounded,
            color: AppColors.primary,
            score: bestScore,
            badge: bestBadge,
            onTap: () async {
              final result = await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const QuickMathChallengePage(),
                ),
              );
              if (result == true) _loadBestResult();
            },
          ),
          _PuzzleCard(
            title: 'Pattern Hunt',
            description:
                'Fill the missing term and sharpen number pattern recognition.',
            icon: Icons.linear_scale_rounded,
            color: AppColors.secondary,
            score: seqBestScore,
            badge: seqBestBadge,
            onTap: () async {
              final result = await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const NumberSequenceIntroPage(),
                ),
              );
              if (result == true) _loadBestResult();
            },
          ),
        ],
      ),
    );
  }
}

class _PuzzleCard extends StatelessWidget {
  const _PuzzleCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.score,
    required this.badge,
    required this.onTap,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final int? score;
  final String? badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      margin: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon, color: color, size: 30),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.mutedInk,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (score != null) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                AppStatPill(label: 'Best score', value: '$score', color: color),
                AppStatPill(
                  label: 'Badge',
                  value: (badge ?? 'none').toUpperCase(),
                  color: color,
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          ElevatedButton(onPressed: onTap, child: const Text('Open challenge')),
        ],
      ),
    );
  }
}
