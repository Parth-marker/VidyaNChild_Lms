import 'package:flutter/material.dart';
import 'package:lms_project/theme/app_shell.dart';
import 'package:lms_project/theme/app_text_styles.dart';
import 'package:lms_project/theme/app_theme.dart';
import 'package:lms_project/features/games/quiz_storage.dart';
import 'package:lms_project/features/games/number_sequence_game_page.dart';

class NumberSequenceIntroPage extends StatefulWidget {
  const NumberSequenceIntroPage({super.key});

  @override
  State<NumberSequenceIntroPage> createState() =>
      _NumberSequenceIntroPageState();
}

class _NumberSequenceIntroPageState extends State<NumberSequenceIntroPage> {
  int? bestTime;
  int? bestScore;
  String? bestBadge;

  @override
  void initState() {
    super.initState();
    _loadBestResult();
  }

  Future<void> _loadBestResult() async {
    final time = await QuizStorage.getSequenceBestTime();
    final score = await QuizStorage.getSequenceBestScore();
    final badge = await QuizStorage.getSequenceBestBadge();

    setState(() {
      bestTime = time;
      bestScore = score;
      bestBadge = badge;
    });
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
          title: Text('Pattern Hunt', style: AppTextStyles.h1Teal),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: const Icon(
                      Icons.linear_scale_rounded,
                      size: 44,
                      color: AppColors.secondary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Pattern Hunt',
                    style: AppTextStyles.h1Purple.copyWith(fontSize: 28),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '20 questions • Spot the missing term!',
                    style: AppTextStyles.body.copyWith(
                      fontSize: 16,
                      color: AppColors.mutedInk,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),
                  _BestSequenceScoreCard(
                    time: bestTime,
                    score: bestScore,
                    badge: bestBadge,
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () async {
                      final result = await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const NumberSequenceGamePage(),
                        ),
                      );

                      if (result == true) {
                        _loadBestResult();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 56),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.play_arrow_rounded, size: 28),
                        const SizedBox(width: 8),
                        Text(
                          'Start Puzzle',
                          style: AppTextStyles.buttonPrimary.copyWith(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  AppSurfaceCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.info_outline_rounded,
                              color: AppColors.primary,
                              size: 22,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'How to Play',
                              style: AppTextStyles.body.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const _InstructionItem(
                            'Answer 20 pattern-recognition questions'),
                        const _InstructionItem(
                            'First 12 are medium, last 8 are hard difficulty'),
                        const _InstructionItem(
                            'Each correct answer gives 1 point (max 20)'),
                        const SizedBox(height: 12),
                        Text(
                          'Medal Requirements',
                          style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const _InstructionItem(
                            'Gold: ≥18 correct AND finished in ≤5 minutes'),
                        const _InstructionItem(
                            'Silver: ≥15 correct AND finished in ≤8 minutes'),
                        const _InstructionItem(
                            'Bronze: ≥12 correct AND finished in ≤10 minutes'),
                        const _InstructionItem('Below this: Grey'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BestSequenceScoreCard extends StatelessWidget {
  final int? time;
  final int? score;
  final String? badge;

  const _BestSequenceScoreCard({
    required this.time,
    required this.score,
    required this.badge,
  });

  Color _getBadgeColor() {
    if (badge == null) return const Color(0xFF808080); // Grey

    switch (badge!.toLowerCase()) {
      case 'gold':
        return const Color(0xFFFFD700);
      case 'silver':
        return const Color(0xFFC0C0C0);
      case 'bronze':
        return const Color(0xFFCD7F32);
      default:
        return const Color(0xFF808080);
    }
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes}m ${secs}s';
  }

  @override
  Widget build(BuildContext context) {
    if (time == null || score == null) {
      return AppSurfaceCard(
        padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 20),
        child: Column(
          children: [
            Text(
              'Best Attempt',
              style: AppTextStyles.body.copyWith(
                color: AppColors.mutedInk,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'No record yet',
              style: AppTextStyles.h1Purple.copyWith(
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _getBadgeColor(),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 24,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'Best Attempt',
            style: AppTextStyles.body.copyWith(
              color: Colors.white.withValues(alpha: 0.92),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$score/20',
            style: AppTextStyles.h1Purple.copyWith(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _formatTime(time!),
            style: AppTextStyles.body.copyWith(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (badge != null) ...[
            const SizedBox(height: 4),
            Text(
              badge!.toUpperCase(),
              style: AppTextStyles.body.copyWith(
                color: Colors.white.withValues(alpha: 0.95),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InstructionItem extends StatelessWidget {
  final String text;

  const _InstructionItem(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.body.copyWith(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}


