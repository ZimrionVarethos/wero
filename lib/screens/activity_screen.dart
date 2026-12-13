import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/providers/auth_providers.dart';
import '../core/providers/community_providers.dart';
import '../core/providers/magma_providers.dart';
import '../core/providers/highlight_providers.dart';
import '../core/providers/supabase_providers.dart';
import '../routing/app_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../widgets/app_bottom_navigation.dart';
import '../widgets/app_header.dart';
import '../widgets/atlas_scaffold.dart';
import '../widgets/cards/app_card.dart';
import '../widgets/tera_assistant_launcher.dart';
import '../widgets/mitigation_video_entry.dart';
import 'activity/widgets/disaster_highlights.dart';
import 'activity/widgets/greeting_banner.dart';
import 'activity/widgets/local_community_section.dart';
import 'activity/widgets/quick_access_bar.dart';

class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key});

  static const routeName = '/activity';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final profile = ref.watch(userProfileProvider).asData?.value;
    final regions = ref.watch(regionsListProvider).asData?.value;
    final regionName =
        regions
            ?.where((region) => region.id == profile?.regionId)
            .firstOrNull
            ?.name ??
        profile?.regionName;
    final recentPosts = ref.watch(recentLocalPostsProvider);

    return AtlasScaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppHeader(showBackButton: Navigator.canPop(context)),
      body: SafeArea(
        top: false,
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(recentLocalPostsProvider);
            ref.invalidate(magmaVolcanoesProvider);
            ref.invalidate(highlightQuakeProvider);
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pagePadding,
              AppSpacing.base,
              AppSpacing.pagePadding,
              96,
            ),
            children: [
              GreetingBanner(
                displayName: profile?.displayName,
                regionName: regionName,
                onRegionPressed: () => context.push(
                  user == null ? AppRoutes.onboardingRegion : AppRoutes.profile,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const DisasterHighlights(),
              const SizedBox(height: AppSpacing.xl),
              Text('Peta dan bantuan', style: AppTextStyles.sectionTitle),
              const SizedBox(height: AppSpacing.md),
              _ActionableRowCard(
                title: 'Peta bantuan & evakuasi',
                subtitle: 'Titik kumpul, posko, dan metadata tersimpan',
                icon: Icons.map_outlined,
                featured: true,
                onTap: () => context.push(AppRoutes.evacuation),
              ),
              const SizedBox(height: AppSpacing.md),
              _ActionableRowCard(
                title: 'Pembaruan MAGMA wilayah pantauan',
                subtitle: 'Inbox laporan resmi gunung yang kamu ikuti',
                icon: Icons.notifications_outlined,
                onTap: () => context.push('/magma-notifications'),
              ),
              const SizedBox(height: AppSpacing.md),
              _ActionableRowCard(
                title: 'Tugas relawan',
                subtitle: 'Tanggapi permintaan SOS yang ditugaskan posko',
                icon: Icons.volunteer_activism_outlined,
                onTap: () => context.push('/volunteer-tasks'),
              ),
              const SizedBox(height: AppSpacing.lg),
              const QuickAccessBar(),
              const SizedBox(height: AppSpacing.lg),
              const MitigationVideoEntry(),
              const SizedBox(height: AppSpacing.xl),
              LocalCommunitySection(
                cityName: regionName ?? 'Sekitar',
                postsAsync: recentPosts,
                onRetry: () => ref.invalidate(recentLocalPostsProvider),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNavigation(currentTab: AtlasTab.home),
      floatingActionButton: TeraAssistantLauncher(
        onPressed: () => context.push(AppRoutes.assistant),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

class _ActionableRowCard extends StatelessWidget {
  const _ActionableRowCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.featured = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final bool featured;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      featured: featured,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: featured ? AppColors.peach : AppColors.canvas,
              shape: BoxShape.circle,
              border: Border.all(
                color: featured ? AppColors.navy : AppColors.line,
              ),
            ),
            child: Icon(
              icon,
              size: 20,
              color: featured ? AppColors.orange : AppColors.navy,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.cardTitle),
                const SizedBox(height: 4),
                Text(subtitle, style: AppTextStyles.caption),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.navy,
            size: 22,
          ),
        ],
      ),
    );
  }
}
