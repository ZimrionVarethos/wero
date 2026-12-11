import '../widgets/atlas_section_hero.dart';
import '../widgets/volcano_tour_entry.dart';
import '../widgets/atlas_scaffold.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/providers/auth_providers.dart';
import '../core/providers/magma_providers.dart';
import '../core/providers/community_providers.dart';
import '../routing/app_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../widgets/app_bottom_navigation.dart';
import '../widgets/app_header.dart';
import '../widgets/tera_assistant_launcher.dart';
import 'activity/widgets/condition_summary_banner.dart';
import 'activity/widgets/local_community_section.dart';
import 'activity/widgets/quick_access_bar.dart';
import 'operations/widgets/sos_button.dart';

class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key});

  static const routeName = '/activity';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
      backgroundColor: AppColors.backgroundCream,
      appBar: AppHeader(showBackButton: Navigator.canPop(context)),
      body: SafeArea(
        top: false,
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(recentLocalPostsProvider);
            ref.invalidate(magmaVolcanoesProvider);
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.pagePadding),
            children: [
              Semantics(
                header: true,
                child: Text('Beranda', style: AppTextStyles.display),
              ),
              const SizedBox(height: AppSpacing.xs),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => context.go(AppRoutes.profile),
                  icon: const Icon(Icons.place_outlined, size: 18),
                  label: Text(regionName ?? 'Atur wilayah di Profil'),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              const SosButton(),
              const SizedBox(height: 16),
              AtlasSectionHero(
                eyebrow: 'Wero · Ruang siaga',
                title: 'Lebih siap,\nlebih tenang.',
                description: 'Baca sumber resmi, kenali lingkungan, dan siapkan bantuan bersama.',
                icon: Icons.wb_sunny_outlined,
                trailing: OutlinedButton.icon(
                  onPressed: () => context.push(AppRoutes.volcanoTour),
                  icon: const Icon(Icons.view_in_ar_outlined),
                  label: const Text('Tur gunung 3D'),
                ),
              ),
              const SizedBox(height: 18),
              const ConditionSummaryBanner(),
              TextButton.icon(
                onPressed: () => context.push('/volunteer-tasks'),
                icon: const Icon(Icons.volunteer_activism),
                label: const Text('Tugas relawan'),
              ),
              TextButton.icon(
                onPressed: () => context.push('/magma-notifications'),
                icon: const Icon(Icons.notifications_outlined),
                label: const Text('Pembaruan MAGMA wilayah pantauan'),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text('Peta dan bantuan', style: AppTextStyles.sectionTitle),
              const SizedBox(height: AppSpacing.sm),
              _AtlasShortcut(
                title: 'Peta evakuasi',
                subtitle: 'Titik kumpul, posko, dan data posko tersimpan',
                icon: Icons.map_outlined,
                background: const Color(0xFFDCE5EF),
                onTap: () => context.push(AppRoutes.evacuation),
              ),
              const SizedBox(height: AppSpacing.sm),
              const SizedBox(height: AppSpacing.lg),
              const QuickAccessBar(),
              const SizedBox(height: AppSpacing.lg),
              const VolcanoTourEntry(),
              const SizedBox(height: AppSpacing.xl),
              LocalCommunitySection(
                cityName: regionName ?? 'Lokal',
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

class _AtlasShortcut extends StatelessWidget {
  const _AtlasShortcut({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.background,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color background;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.borderNeutral),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: AppColors.primaryNavy),
        title: Text(title, style: AppTextStyles.cardTitle),
        subtitle: Text(subtitle, style: AppTextStyles.bodySecondary),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}
