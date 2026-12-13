import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wero/theme/wero_icons.dart';

import '../../core/providers/auth_providers.dart';
import '../../core/providers/community_providers.dart';
import '../../routing/app_router.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/app_bottom_navigation.dart';
import '../../widgets/app_feedback.dart';
import '../../widgets/app_header.dart';
import '../../widgets/atlas_scaffold.dart';
import 'widgets/community_filter_sheet.dart';
import 'widgets/empty_region_prompt.dart';
import 'widgets/post_card.dart';

class CommunityFeedScreen extends ConsumerStatefulWidget {
  const CommunityFeedScreen({super.key});

  @override
  ConsumerState<CommunityFeedScreen> createState() =>
      _CommunityFeedScreenState();
}

class _CommunityFeedScreenState extends ConsumerState<CommunityFeedScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(communityFeedProvider.notifier).loadInitial();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(communityFeedProvider);
    final profile = ref.watch(userProfileProvider).asData?.value;
    final hasActiveFilter =
        state.selectedCategoryId != null || state.scope != 'LOCAL';

    return AtlasScaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppHeader(
        title: 'Komunitas',
        showBackButton: false,
        prefixActions: [_buildFilterButton(hasActiveFilter)],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildSearchBar(),
            if (state.isOffline) _buildOfflineBanner(),
            Expanded(child: _buildBody(state, profile?.regionId)),
          ],
        ),
      ),
      floatingActionButton: Semantics(
        button: true,
        label: 'Tulis kabar komunitas',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => context.push('/community/create'),
            borderRadius: BorderRadius.circular(999),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.navy,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AppColors.navyDeep, width: 1.5),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.navyDeep,
                    offset: Offset(0, 3),
                    blurRadius: 0,
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(6, 6, 16, 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: const BoxDecoration(
                        color: AppColors.peach,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        WeroIcons.edit_outlined,
                        color: AppColors.orange,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 8),
                    ExcludeSemantics(
                      child: Text(
                        'Tulis Kabar',
                        style: AppTextStyles.label.copyWith(
                          color: AppColors.onHero,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNavigation(
        currentTab: AtlasTab.community,
      ),
    );
  }

  Widget _buildFilterButton(bool hasActiveFilter) {
    return Stack(
      alignment: Alignment.center,
      children: [
        IconButton(
          icon: const Icon(WeroIcons.tune_rounded, size: 21),
          color: AppColors.navy,
          tooltip: 'Filter Berita & Kategori',
          onPressed: () => CommunityFilterSheet.show(context),
        ),
        if (hasActiveFilter)
          Positioned(
            top: 10,
            right: 10,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: AppColors.orange,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.surface, width: 1.5),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        AppSpacing.md,
        AppSpacing.pagePadding,
        AppSpacing.sm,
      ),
      child: WeroSearchField(
        controller: _searchController,
        hintText: 'Cari topik atau kabar lingkungan…',
        showClear: _searchController.text.isNotEmpty,
        onChanged: (_) => setState(() {}),
        onClear: () {
          _searchController.clear();
          setState(() {});
          ref.read(communityFeedProvider.notifier).setSearchQuery('');
        },
        onSubmitted: (query) =>
            ref.read(communityFeedProvider.notifier).setSearchQuery(query),
      ),
    );
  }

  Widget _buildOfflineBanner() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        0,
        AppSpacing.pagePadding,
        AppSpacing.sm,
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.peach,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.navy),
        ),
        child: Row(
          children: [
            const Icon(
              WeroIcons.cloud_off_outlined,
              size: 16,
              color: AppColors.orange,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                'Salinan offline: menampilkan kabar tersimpan di perangkat.',
                style: AppTextStyles.caption.copyWith(color: AppColors.navy),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(CommunityFeedState state, String? userRegionId) {
    if (state.scope == 'LOCAL' && userRegionId == null) {
      return EmptyRegionPrompt(
        onConfigureRegion: () => context.go(AppRoutes.profile),
      );
    }

    if (state.isLoading && state.posts.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.pagePadding),
        child: AppFeedbackCard(
          kind: AppFeedbackKind.loading,
          title: 'Memuat kabar warga',
          message: 'Mengambil laporan terbaru dari komunitas.',
          compact: true,
        ),
      );
    }

    if (state.errorMessage != null && state.posts.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => ref.read(communityFeedProvider.notifier).refresh(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          children: [
            const SizedBox(height: AppSpacing.lg),
            AppFeedbackCard(
              kind: state.isOffline
                  ? AppFeedbackKind.offline
                  : AppFeedbackKind.error,
              title: state.isOffline
                  ? 'Kabar tersimpan belum tersedia'
                  : 'Kabar warga belum dapat dimuat',
              message: state.isOffline
                  ? 'Tarik layar ke bawah saat jaringan kembali untuk memperbarui komunitas.'
                  : 'Tarik layar ke bawah atau tekan Coba lagi.',
              onRetry: () => ref.read(communityFeedProvider.notifier).refresh(),
              compact: true,
            ),
          ],
        ),
      );
    }

    if (state.posts.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => ref.read(communityFeedProvider.notifier).refresh(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          children: const [
            SizedBox(height: AppSpacing.lg),
            AppFeedbackCard(
              kind: AppFeedbackKind.empty,
              title: 'Belum ada kabar warga',
              message: 'Jadilah yang pertama berbagi situasi di lingkunganmu.',
              compact: true,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(communityFeedProvider.notifier).refresh(),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pagePadding,
          AppSpacing.xs,
          AppSpacing.pagePadding,
          96,
        ),
        itemCount: state.posts.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, index) {
          final post = state.posts[index];
          return PostCard(
            post: post,
            onTap: () => context.push('/community/detail', extra: post),
          );
        },
      ),
    );
  }
}
