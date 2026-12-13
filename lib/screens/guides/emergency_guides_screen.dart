import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wero/theme/wero_icons.dart';

import '../../core/providers/guide_providers.dart';
import '../../models/emergency_guide.dart';
import '../../routing/app_router.dart';
import '../../services/offline_guide_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/app_feedback.dart';
import '../../widgets/app_header.dart';
import '../../widgets/atlas_scaffold.dart';
import '../../widgets/cards/app_card.dart';
import 'widgets/go_bag_dialog.dart';
import 'widgets/guide_card.dart';

class EmergencyGuidesScreen extends ConsumerStatefulWidget {
  const EmergencyGuidesScreen({super.key});

  static const routeName = '/guides';

  @override
  ConsumerState<EmergencyGuidesScreen> createState() =>
      _EmergencyGuidesScreenState();
}

class _EmergencyGuidesScreenState extends ConsumerState<EmergencyGuidesScreen> {
  final _searchController = TextEditingController();
  GuideCategory? _selectedCategory;
  String _searchQuery = '';

  static const _categories = [
    (null, 'Semua'),
    (GuideCategory.volcano, 'Gunung Api'),
    (GuideCategory.earthquake, 'Gempa'),
    (GuideCategory.landslide, 'Gerakan Tanah'),
    (GuideCategory.flood, 'Banjir'),
    (GuideCategory.fire, 'Kebakaran'),
    (GuideCategory.tsunami, 'Tsunami'),
    (GuideCategory.firstAid, 'P3K'),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = GuideQuery(
      category: _selectedCategory,
      searchQuery: _searchQuery,
    );
    final guides = ref.watch(emergencyGuidesProvider(query));
    final goBagState = ref.watch(goBagChecklistProvider);
    final totalGoBag = OfflineGuideService.defaultGoBagItems.length;

    return AtlasScaffold(
      backgroundColor: AppColors.canvas,
      appBar: const AppHeader(title: 'Panduan Siaga'),
      body: Column(
        children: [
          _buildGoBagBanner(context, goBagState, totalGoBag),
          _buildSearchAndFilters(),
          Expanded(child: _buildGuideList(guides)),
        ],
      ),
    );
  }

  Widget _buildGoBagBanner(
    BuildContext context,
    AsyncValue<Set<String>> goBagState,
    int totalItems,
  ) {
    final checkedCount = goBagState.value?.length ?? 0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        AppSpacing.base,
        AppSpacing.pagePadding,
        0,
      ),
      child: AppCard(
        featured: true,
        onTap: () => GoBagDialog.show(context),
        child: Row(
          children: [
            const WeroIconDisc(
              icon: WeroIcons.backpack_outlined,
              peach: true,
              size: 44,
              iconSize: 21,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tas Siaga Bencana (Go-Bag)',
                    style: AppTextStyles.cardTitle,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '$checkedCount dari $totalItems perlengkapan darurat siap',
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
            const Icon(
              WeroIcons.chevron_right_rounded,
              color: AppColors.navy,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchAndFilters() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        AppSpacing.md,
        AppSpacing.pagePadding,
        AppSpacing.sm,
      ),
      child: Column(
        children: [
          WeroSearchField(
            controller: _searchController,
            hintText: 'Cari panduan (cth: gempa, abu, P3K)…',
            showClear: _searchQuery.isNotEmpty,
            onClear: () {
              _searchController.clear();
              setState(() => _searchQuery = '');
            },
            onChanged: (val) => setState(() => _searchQuery = val.trim()),
          ),
          const SizedBox(height: AppSpacing.sm),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _categories.map((c) {
                final isSelected = _selectedCategory == c.$1;
                return Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.xs + 2),
                  child: ChoiceChip(
                    showCheckmark: false,
                    label: Text(
                      c.$2,
                      style: AppTextStyles.label.copyWith(
                        fontSize: 13,
                        color: isSelected ? AppColors.onHero : AppColors.navy,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: AppColors.navy,
                    backgroundColor: AppColors.surface,
                    side: BorderSide(
                      color: isSelected ? AppColors.navy : AppColors.line,
                    ),
                    onSelected: (_) => setState(() => _selectedCategory = c.$1),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuideList(List<EmergencyGuide> guides) {
    if (guides.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.pagePadding),
        child: AppFeedbackCard(
          kind: AppFeedbackKind.empty,
          title: 'Panduan belum ditemukan',
          message: 'Coba ubah kata kunci pencarian atau pilih kategori lain.',
          compact: true,
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        AppSpacing.xs,
        AppSpacing.pagePadding,
        AppSpacing.xxl,
      ),
      itemCount: guides.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) {
        final guide = guides[index];
        return GuideCard(
          guide: guide,
          onTap: () => context.push(AppRoutes.guideDetail, extra: guide),
        );
      },
    );
  }
}
