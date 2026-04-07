import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:lms_project/features/student_home/search_provider.dart';
import 'package:lms_project/features/student_services/digitized_assignments_page.dart';
import 'package:lms_project/theme/app_shell.dart';
import 'package:lms_project/theme/app_theme.dart';

class SearchResultsPage extends StatefulWidget {
  const SearchResultsPage({super.key});

  @override
  State<SearchResultsPage> createState() => _SearchResultsPageState();
}

class _SearchResultsPageState extends State<SearchResultsPage> {
  late final TextEditingController controller;

  @override
  void initState() {
    super.initState();
    final search = context.read<SearchProvider>();
    controller = TextEditingController(text: search.query);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final search = context.watch<SearchProvider>();

    return AppPageScaffold(
      title: 'Search',
      subtitle: 'Find lessons, assignments, and supporting resources.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSearchPrompt(
            hintText: 'Search topics or resources',
            controller: controller,
            onChanged: search.updateQuery,
          ),
          const SizedBox(height: 16),
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: search.results,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const AppSurfaceCard(
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final docs = snapshot.data ?? [];
              if (docs.isEmpty) {
                return const AppEmptyState(
                  icon: Icons.search_rounded,
                  title: 'No results yet',
                  message:
                      'Try searching for fractions, integers, worksheets, or quiz titles.',
                );
              }

              return AppSurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: docs
                      .map(
                        (doc) => _ResultTile(
                          title: doc['title'] as String? ?? 'Resource',
                          subtitle: doc['type'] as String? ?? '',
                          category: doc['category'] as String?,
                          onTap: () {
                            if (doc['category'] == 'assignment') {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => DigitizedAssignmentsPage(
                                    expandAssignment: doc['title'] as String?,
                                  ),
                                ),
                              );
                            }
                          },
                        ),
                      )
                      .toList(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({
    required this.title,
    required this.subtitle,
    required this.category,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final String? category;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isAssignment = category == 'assignment' || category == 'submission';
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: (isAssignment ? AppColors.primary : AppColors.secondary)
              .withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(
          isAssignment ? Icons.assignment_rounded : Icons.menu_book_rounded,
          color: isAssignment ? AppColors.primary : AppColors.secondary,
        ),
      ),
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      subtitle: Text(
        subtitle,
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: AppColors.mutedInk),
      ),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}
