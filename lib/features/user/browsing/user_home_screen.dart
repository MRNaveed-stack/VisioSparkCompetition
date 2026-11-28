import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/app_providers.dart';
import '../../../models/section_model.dart';
import '../../../app/theme/app_theme.dart';

class UserHomeScreen extends ConsumerWidget {
  const UserHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sectionsAsync = ref.watch(sectionsStreamProvider);
    final locationsAsync = ref.watch(locationsStreamProvider);
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
      backgroundColor: AppTheme.canvasBg,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(sectionsStreamProvider);
            ref.invalidate(locationsStreamProvider);
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // Modern Header with University Branding and Switch to Admin/Role icon
              SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      bottom: BorderSide(
                        color: AppTheme.dividerBorder,
                        width: 1.0,
                      ),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: AppTheme.softIconBg,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.school_rounded,
                                  color: AppTheme.primaryAccent,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'COMSATS UNIVERSITY',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.secondaryText,
                                      letterSpacing: 1.1,
                                    ),
                                  ),
                                  Text(
                                    'Wah Campus Navigator',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.primaryText,
                                      letterSpacing: -0.3,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          // Top Switch Mode Action
                          IconButton(
                            tooltip: 'Change Mode / Settings',
                            icon: const Icon(
                              Icons.swap_horiz_rounded,
                              color: AppTheme.primaryAccent,
                            ),
                            onPressed: () => context.go('/'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Clean Search Trigger Bar
                      InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => context.push('/search'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 13,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.canvasBg,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppTheme.dividerBorder),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.search_rounded,
                                color: AppTheme.primaryAccent,
                                size: 20,
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Search places, teachers or rooms...',
                                  style: TextStyle(
                                    color: AppTheme.secondaryText,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Section Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Campus Sections',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primaryText,
                              letterSpacing: -0.3,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Explore departments, blocks, and amenities',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.secondaryText,
                            ),
                          ),
                        ],
                      ),
                      sectionsAsync.when(
                        data: (secs) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.softIconBg,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${secs.length} Sections',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.primaryAccent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        loading: () => const SizedBox(),
                        error: (_, __) => const SizedBox(),
                      ),
                    ],
                  ),
                ),
              ),

              // Grid of Professional Section Cards (2-column layout)
              sectionsAsync.when(
                data: (sections) {
                  if (sections.isEmpty) {
                    return const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Text(
                          'No sections found. Switch to Admin mode to add sections.',
                          style: TextStyle(color: AppTheme.secondaryText),
                        ),
                      ),
                    );
                  }

                  return SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: isLandscape ? 3 : 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: isLandscape ? 1.35 : 1.15,
                      ),
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final section = sections[index];
                        final locCount = locationsAsync.when(
                          data: (locs) => locs
                              .where((l) => l.sectionId == section.id)
                              .length,
                          loading: () => 0,
                          error: (_, __) => 0,
                        );

                        return _buildProfessionalSectionCard(
                          context,
                          section,
                          locCount,
                        );
                      }, childCount: sections.length),
                    ),
                  );
                },
                loading: () => const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (err, _) => SliverFillRemaining(
                  child: Center(child: Text('Error loading sections: $err')),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 30)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfessionalSectionCard(
    BuildContext context,
    SectionModel section,
    int locationCount,
  ) {
    IconData icon = Icons.domain_rounded;
    Color accent = AppTheme.primaryAccent;

    final lower = section.name.toLowerCase();
    if (lower.contains('lab')) {
      icon = Icons.biotech_rounded;
      accent = const Color(0xFF0D9488); // Teal
    } else if (lower.contains('department')) {
      icon = Icons.account_balance_rounded;
      accent = AppTheme.primaryAccent;
    } else if (lower.contains('admin')) {
      icon = Icons.assured_workload_rounded;
      accent = const Color(0xFF4F46E5); // Indigo
    } else if (lower.contains('facility') || lower.contains('library')) {
      icon = Icons.local_library_rounded;
      accent = const Color(0xFF2563EB); // Blue
    } else if (lower.contains('food') ||
        lower.contains('cafeteria') ||
        lower.contains('sports')) {
      icon = Icons.sports_tennis_rounded;
      accent = const Color(0xFFD97706); // Amber
    }

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        context.push('/section-details', extra: section);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.dividerBorder, width: 1.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Top Row: Custom Styled Icon Badge & Arrow
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: accent, size: 22),
                ),
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: AppTheme.canvasBg,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    size: 14,
                    color: AppTheme.secondaryText,
                  ),
                ),
              ],
            ),

            // Bottom Column: Section Name & Count
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  section.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryText,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$locationCount ${locationCount == 1 ? 'place' : 'places'}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.secondaryText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
