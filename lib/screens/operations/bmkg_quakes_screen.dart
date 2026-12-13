import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/bmkg_providers.dart';
import '../../models/bmkg_quake.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/app_feedback.dart';
import '../../widgets/app_header.dart';
import '../../widgets/atlas_scaffold.dart';
import 'widgets/bmkg_alert_detail_sheet.dart';
import 'widgets/disaster_history_tile.dart';

class BmkgQuakesScreen extends ConsumerStatefulWidget {
  const BmkgQuakesScreen({super.key});

  @override
  ConsumerState<BmkgQuakesScreen> createState() => _BmkgQuakesScreenState();
}

class _BmkgQuakesScreenState extends ConsumerState<BmkgQuakesScreen> {
  final _searchController = TextEditingController();
  String _selectedFilter = 'ALL';
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDetail(BmkgQuake quake) {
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

  List<BmkgQuake> _filterQuakes(List<BmkgQuake> list) {
    return list.where((q) {
      if (_selectedFilter == 'M5' && q.magnitude < 5.0) return false;
      if (_selectedFilter == 'FELT' &&
          (q.dirasakan == null || q.dirasakan!.isEmpty)) {
        return false;
      }
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchWilayah = q.wilayah.toLowerCase().contains(query);
        final matchDirasakan =
            q.dirasakan?.toLowerCase().contains(query) ?? false;
        return matchWilayah || matchDirasakan;
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final quakesAsync = ref.watch(recentBmkgQuakesProvider);

    return AtlasScaffold(
      backgroundColor: AppColors.canvas,
      appBar: const AppHeader(title: 'Gempa BMKG'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pagePadding,
              AppSpacing.md,
              AppSpacing.pagePadding,
              AppSpacing.xs,
            ),
            child: WeroSearchField(
              controller: _searchController,
              hintText: 'Cari wilayah gempa (cth: Yogyakarta, Maluku)…',
              showClear: _searchQuery.isNotEmpty,
              onClear: () {
                _searchController.clear();
                setState(() => _searchQuery = '');
              },
              onChanged: (val) => setState(() => _searchQuery = val.trim()),
            ),
          ),
          _buildFilterChips(),
          Expanded(
            child: quakesAsync.when(
              data: (quakes) {
                final filtered = _filterQuakes(quakes);
                if (filtered.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(AppSpacing.pagePadding),
                    child: AppFeedbackCard(
                      kind: AppFeedbackKind.empty,
                      title: 'Gempa tidak ditemukan',
                      message: 'Tidak ada catatan gempa yang sesuai pencarian.',
                      compact: true,
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => ref.refresh(recentBmkgQuakesProvider),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(AppSpacing.pagePadding),
                    itemCount: filtered.length,
                    itemBuilder: (context, i) => DisasterHistoryTile(
                      quake: filtered[i],
                      onTap: () => _openDetail(filtered[i]),
                    ),
                  ),
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.all(AppSpacing.pagePadding),
                child: AppFeedbackCard(
                  kind: AppFeedbackKind.loading,
                  title: 'Memuat data BMKG',
                  message: 'Mengambil daftar kejadian gempa terkini.',
                  compact: true,
                ),
              ),
              error: (_, _) => Padding(
                padding: const EdgeInsets.all(AppSpacing.pagePadding),
                child: AppFeedbackCard(
                  kind: AppFeedbackKind.error,
                  title: 'Data gempa belum tersedia',
                  message: 'Periksa koneksi lalu coba lagi.',
                  onRetry: () => ref.invalidate(recentBmkgQuakesProvider),
                  compact: true,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    const filters = [
      ('ALL', 'Semua Gempa'),
      ('M5', 'M ≥ 5.0'),
      ('FELT', 'Gempa Dirasakan'),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.pagePadding,
        vertical: AppSpacing.xs,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: filters.map((f) {
            final isSelected = _selectedFilter == f.$1;
            return Padding(
              padding: const EdgeInsets.only(right: AppSpacing.xs + 2),
              child: ChoiceChip(
                showCheckmark: false,
                label: Text(
                  f.$2,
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
                onSelected: (_) => setState(() => _selectedFilter = f.$1),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
