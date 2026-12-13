import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wero/theme/wero_icons.dart';

import '../core/providers/bmkg_providers.dart';
import '../models/bmkg_quake.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_header.dart';
import '../widgets/atlas_scaffold.dart';
import '../widgets/atlas_section_hero.dart';
import 'operations/widgets/bmkg_alert_detail_sheet.dart';
import 'operations/widgets/disaster_history_tile.dart';
import 'operations/widgets/disaster_summary_tiles.dart';
import 'operations/widgets/executive_alert_card.dart';

class StatisticsScreen extends ConsumerStatefulWidget {
  const StatisticsScreen({super.key});

  static const routeName = '/statistics';

  @override
  ConsumerState<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends ConsumerState<StatisticsScreen> {
  String _selectedFilter = 'Semua';
  static const _filterOptions = ['Semua', 'M ≥ 5.0', 'Dirasakan'];

  void _openDetail(BuildContext context, BmkgQuake quake) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => BmkgAlertDetailSheet(quake: quake),
    );
  }

  @override
  Widget build(BuildContext context) {
    final latestQuakeAsync = ref.watch(latestBmkgQuakeProvider);
    final recentQuakesAsync = ref.watch(recentBmkgQuakesProvider);

    return AtlasScaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppHeader(
        title: 'Riwayat Gempa · BMKG',
        showBackButton: Navigator.canPop(context),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(latestBmkgQuakeProvider);
          ref.invalidate(recentBmkgQuakesProvider);
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pagePadding,
            AppSpacing.base,
            AppSpacing.pagePadding,
            AppSpacing.xxl,
          ),
          children: [
            const AtlasSectionHero(
              eyebrow: 'Sumber kegempaan · BMKG TEWS',
              title: 'Catatan gempa\ndan peringatan.',
              description:
                  'Informasi gempa ditampilkan dari BMKG dan terpisah dari level aktivitas gunung api PVMBG.',
              icon: WeroIcons.waves_outlined,
            ),
            const SizedBox(height: AppSpacing.base),
            latestQuakeAsync.maybeWhen(
              data: (quake) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DisasterSummaryTiles(quake: quake),
                  const SizedBox(height: AppSpacing.lg),
                  Text('Gempa Terbaru', style: AppTextStyles.sectionTitle),
                  const SizedBox(height: AppSpacing.sm),
                  ExecutiveAlertCard(quake: quake),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
              orElse: () => const SizedBox.shrink(),
            ),
            Text('Riwayat Gempa Terkini', style: AppTextStyles.sectionTitle),
            const SizedBox(height: AppSpacing.sm),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _filterOptions.map((f) {
                  final isSelected = _selectedFilter == f;
                  return Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.xs + 2),
                    child: ChoiceChip(
                      showCheckmark: false,
                      label: Text(
                        f,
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
                      onSelected: (_) => setState(() => _selectedFilter = f),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            recentQuakesAsync.when(
              data: (quakes) {
                final filtered = quakes.where((q) {
                  if (_selectedFilter == 'M ≥ 5.0') return q.magnitude >= 5.0;
                  if (_selectedFilter == 'Dirasakan') {
                    return q.dirasakan != null && q.dirasakan!.isNotEmpty;
                  }
                  return true;
                }).toList();

                if (filtered.isEmpty) {
                  return const AppFeedbackCard(
                    kind: AppFeedbackKind.empty,
                    title: 'Belum ada gempa di kategori ini',
                    message: 'Ubah filter kategori untuk melihat catatan lain.',
                    compact: true,
                  );
                }

                return Column(
                  children: filtered
                      .map(
                        (quake) => DisasterHistoryTile(
                          quake: quake,
                          onTap: () => _openDetail(context, quake),
                        ),
                      )
                      .toList(),
                );
              },
              loading: () => const AppFeedbackCard(
                kind: AppFeedbackKind.loading,
                title: 'Memuat riwayat gempa',
                message: 'Mengambil pembaruan BMKG yang tersedia.',
                compact: true,
              ),
              error: (_, _) => AppFeedbackCard(
                kind: AppFeedbackKind.error,
                title: 'Riwayat belum dapat dimuat',
                message: 'Coba lagi untuk mengambil data dari BMKG.',
                onRetry: () => ref.invalidate(recentBmkgQuakesProvider),
                compact: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
