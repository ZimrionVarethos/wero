import '../../widgets/magma_status.dart';
import 'magma_reports.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/magma_providers.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/app_bottom_navigation.dart';
import '../../widgets/app_feedback.dart';
import '../../widgets/app_header.dart';
import '../../widgets/atlas_scaffold.dart';
import '../../widgets/atlas_section_hero.dart';
import '../../widgets/cards/app_card.dart';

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
        title: 'Pantauan MAGMA',
        actions: [
          IconButton(
            tooltip: 'Pembaruan pantauan',
            onPressed: () => context.push('/magma-notifications'),
            icon: const Icon(Icons.notifications_outlined),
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
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            AtlasSectionHero(
              eyebrow: 'Sumber resmi · PVMBG',
              title: detail == null
                  ? 'Kenali gunung\npantauanmu.'
                  : 'Baca laporan,\npahami sumbernya.',
              description: magmaDisclaimer,
              imageAsset: 'assets/images/atlas/merapi.webp',
              trailing: OutlinedButton.icon(
                onPressed: () => context.push('/volcano-tour'),
                icon: const Icon(Icons.view_in_ar_outlined),
                label: const Text('Jelajahi gunung 3D'),
              ),
            ),
            const SizedBox(height: 20),
            if (detail == null) ...[
              TextField(
                decoration: const InputDecoration(
                  hintText: 'Cari gunung atau wilayah',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
                onChanged: (value) =>
                    setState(() => _search = value.toLowerCase()),
              ),
              const SizedBox(height: 12),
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
                        padding: const EdgeInsets.only(bottom: 12),
                        child: AppCard(
                          borderColor: item['code'] == selected
                              ? AppColors.accentOrange
                              : null,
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
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFE8D7),
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: const Icon(
                                      Icons.volcano_outlined,
                                      color: AppColors.accentOrange,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item['name'] as String,
                                          style: AppTextStyles.screenTitle,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${item['regency']}, ${item['province']}',
                                          style: AppTextStyles.caption,
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (detail == null)
                                    const Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 20,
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
                        ),
                      ),
                  ],
                );
              },
            ),
            if (detail != null) ...[
              const SizedBox(height: 12),
              Text('Laporan aktivitas', style: AppTextStyles.screenTitle),
              MagmaReports(code: detail, publicationId: widget.publicationId),
            ],
          ],
        ),
      ),
    );
  }
}
