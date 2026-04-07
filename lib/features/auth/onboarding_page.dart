import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lms_project/features/auth/login_page.dart';
import 'package:lms_project/features/auth/signup_page.dart';
import 'package:lms_project/theme/app_shell.dart';
import 'package:lms_project/theme/app_theme.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  static const seenKey = 'seen_onboarding';

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _page = 0;

  final _items = const [
    _OnboardingItem(
      title: 'A cleaner place to learn',
      description:
          'Lessons, assignments, and progress are easier to find and easier to read.',
      note: 'Designed for calm daily use',
      icon: Icons.menu_book_rounded,
    ),
    _OnboardingItem(
      title: 'Student flow stays lightweight',
      description:
          'Move from study support to assignments and puzzle practice without extra clutter.',
      note: 'Built for focus, not noise',
      icon: Icons.auto_graph_rounded,
    ),
    _OnboardingItem(
      title: 'Teacher tools stay organized',
      description:
          'Draft, publish, and review class work from a simpler workspace.',
      note: 'Fewer distractions, clearer actions',
      icon: Icons.draw_rounded,
    ),
  ];

  Future<void> _completeOnboarding(Widget destination) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(OnboardingPage.seenKey, true);
    if (!mounted) return;
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => destination));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.pageGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const _BrandTag(),
                    TextButton(
                      onPressed: () => _completeOnboarding(const LoginPage()),
                      child: const Text('Skip'),
                    ),
                  ],
                ),
                const SizedBox(height: 36),
                Text(
                  'VidyaNChild',
                  style: Theme.of(
                    context,
                  ).textTheme.headlineMedium?.copyWith(fontSize: 36),
                ),
                const SizedBox(height: 8),
                Text(
                  'Learning support for students and teachers, redesigned to feel quieter and more direct.',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(color: AppColors.mutedInk),
                ),
                const SizedBox(height: 28),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _items.length,
                    onPageChanged: (value) => setState(() => _page = value),
                    itemBuilder: (context, index) {
                      final current = _items[index];
                      return AppSurfaceCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: AppColors.surfaceAlt,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Icon(
                                current.icon,
                                color: AppColors.primary,
                                size: 26,
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              current.title,
                              style: Theme.of(
                                context,
                              ).textTheme.headlineSmall?.copyWith(fontSize: 28),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              current.description,
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceAlt,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Text(
                                current.note,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: List.generate(
                    _items.length,
                    (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.only(right: 8),
                      width: _page == index ? 22 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _page == index
                            ? AppColors.primary
                            : AppColors.primary.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: _page == _items.length - 1
                      ? () => _completeOnboarding(const SignUpPage())
                      : () => _pageController.nextPage(
                          duration: const Duration(milliseconds: 260),
                          curve: Curves.easeOut,
                        ),
                  child: Text(
                    _page == _items.length - 1 ? 'Create account' : 'Next',
                  ),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () => _completeOnboarding(const LoginPage()),
                  child: const Text('I already have an account'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandTag extends StatelessWidget {
  const _BrandTag();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.menu_book_rounded, size: 18, color: AppColors.primary),
          SizedBox(width: 8),
          Text('VidyaNChild'),
        ],
      ),
    );
  }
}

class _OnboardingItem {
  const _OnboardingItem({
    required this.title,
    required this.description,
    required this.note,
    required this.icon,
  });

  final String title;
  final String description;
  final String note;
  final IconData icon;
}
