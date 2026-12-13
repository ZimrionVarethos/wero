import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wero/theme/wero_icons.dart';

import '../../core/providers/magma_providers.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/app_bottom_navigation.dart';
import '../../widgets/app_feedback.dart';
import '../../widgets/app_header.dart';
import '../../widgets/atlas_primary_button.dart';
import '../../widgets/atlas_scaffold.dart';
import '../../widgets/atlas_section_hero.dart';
import '../../widgets/cards/app_card.dart';
import '../../widgets/magma_status.dart';
import 'magma_reports.dart';

class MagmaScreen extends ConsumerStatefulWidget {
  const MagmaScreen({super.key, this.volcanoCode, this.publicationId});
  final String? volcanoCode;
  final String? publicationId;
  @override
  ConsumerState<MagmaScreen> createState() => _MagmaScreenState();
}

class _MagmaScreenState extends ConsumerState<MagmaScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(magmaVolcanoesProvider);
    final selected = ref.watch(selectedVolcanoProvider).asData?.value;
    final detail = widget.volcanoCode;

    return AtlasScaffold(
      appBar: AppHeader(
        title: 'Kabar Gunung · MAGMA',
        actions: [
          IconButton(
            tooltip: 'Pembaruan pantauan',
            onPressed: () => context.push('/magma-notifications'),
            icon: const Icon(WeroIcons.notifications_outlined),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNavigation(
        currentTab: AtlasTab.explore,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(magmaVolcanoesProvider);
          if (detail != null) ref.invalidate(magmaReportsProvider(detail));
          if (widget.publicationId != null) {
            ref.invalidate(magmaPublicationProvider(widget.publicationId!));
          }
          await ref.read(magmaVolcanoesProvider.future);
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pagePadding,
            AppSpacing.base,
            AppSpacing.pagePadding,
            32,
          ),
          children: [
            AtlasSectionHero(
              eyebrow: 'Sumber resmi · PVMBG',
              title: detail == null
                  ? 'Kenali gunung\npantauanmu.'
                  : 'Baca laporan,\npahami sumbernya.',
              description: magmaDisclaimer,
              imageAsset: 'assets/images/atlas/merapi-fajar-mobile.jpg',
              imageAlignment: const Alignment(0, -0.60),
              trailing: WeroSecondaryButton(
                label: 'Jelajahi gunung 3D',
                icon: WeroIcons.view_in_ar_outlined,
                onPressed: () => context.push('/volcano-tour'),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (detail == null) ...[
              TextField(
                decoration: const InputDecoration(
                  hintText: 'Cari gunung atau wilayah',
                  prefixIcon: Icon(WeroIcons.search_rounded),
                ),
                onChanged: (value) =>
                    setState(() => _search = value.toLowerCase()),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            catalog.when(
              loading: () => const AppFeedbackCard(
                kind: AppFeedbackKind.loading,
                title: 'Memuat pantauan',
                message: 'Mengambil salinan laporan dari sumber resmi.',
                compact: true,
              ),
              error: (_, _) => AppFeedbackCard(
                kind: AppFeedbackKind.error,
                title: 'Pantauan belum tersedia',
                message: 'Periksa koneksi atau coba lagi. Salinan resmi akan muncul setelah sinkronisasi tersedia.',
                onRetry: () => ref.invalidate(magmaVolcanoesProvider),
              ),
              data: (data) {
                final rows = data.items
                    .where((item) => detail == null || item['code'] == detail)
                    .where(
                      (item) =>
                          '${item['name']} ${item['regency']} ${item['province']}'
                              .toLowerCase()
                              .contains(_search),
                    )
                    .toList();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    MagmaTimestamp(data: data),
                    if (detail == null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Text(
                          '${rows.length} gunung dalam katalog',
                          style: AppTextStyles.sectionTitle,
                        ),
                      ),
                    if (rows.isEmpty)
                      const AppFeedbackCard(
                        kind: AppFeedbackKind.empty,
                        title: 'Gunung belum ditemukan',
                        message: 'Coba nama gunung atau wilayah lain.',
                      ),
                    for (final item in rows)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: _VolcanoCatalogCard(
                          item: item,
                          isSelected: item['code'] == selected,
                          isDetailView: detail != null,
                          onTap: detail != null
                              ? null
                              : () async {
                                  try {
                                    await ref
                                        .read(selectedVolcanoProvider.notifier)
                                        .select(item['code'] as String);
                                  } catch (_) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Pilihan tersimpan di perangkat; sinkronisasi notifikasi belum berhasil.',
                                              ),
                                            ),
                                          );
                                    }
                                  }
                                  if (context.mounted) {
                                    context.push('/magma/${item['code']}');
                                  }
                                },
                        ),
                      ),
                  ],
                );
              },
            ),
            if (detail != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text('Laporan aktivitas', style: AppTextStyles.screenTitle),
              const SizedBox(height: AppSpacing.sm),
              MagmaReports(code: detail, publicationId: widget.publicationId),
            ],
          ],
        ),
      ),
    );
  }
}

class _VolcanoCatalogCard extends StatelessWidget {
  const _VolcanoCatalogCard({
    required this.item,
    required this.isSelected,
    required this.isDetailView,
    required this.onTap,
  });

  final Map<String, dynamic> item;
  final bool isSelected;
  final bool isDetailView;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      featured: isSelected,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.peach : AppColors.canvas,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? AppColors.navy : AppColors.line,
                  ),
                ),
                child: Icon(
                  WeroIcons.volcano_outlined,
                  color: isSelected ? AppColors.orange : AppColors.navy,
                  size: 21,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            item['name'] as String,
                            style: AppTextStyles.screenTitle,
                          ),
                        ),
                        if (isSelected) ...[
                          const SizedBox(width: 6),
                          const Icon(
                            WeroIcons.check_circle_rounded,
                            size: 18,
                            color: AppColors.navy,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${item['regency']}, ${item['province']}',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              if (!isDetailView)
                const Icon(
                  WeroIcons.chevron_right_rounded,
                  size: 22,
                  color: AppColors.navy,
                ),
            ],
          ),
          const SizedBox(height: 14),
          MagmaActivityLabel(
            label: item['activityLabel'] as String,
            level: item['activityLevel'] as int,
          ),
          const SizedBox(height: 8),
          Text(
            'Berlaku sejak: ${item['statusSince'] ?? 'tidak tersedia'}',
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }
}
