import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wero/theme/wero_icons.dart';

import '../core/providers/magma_providers.dart';
import '../routing/app_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_header.dart';
import '../widgets/atlas_scaffold.dart';
import '../widgets/cards/app_card.dart';
import '../widgets/magma_status.dart';

class OnboardingRegionScreen extends ConsumerStatefulWidget {
  const OnboardingRegionScreen({super.key});
  @override
  ConsumerState<OnboardingRegionScreen> createState() =>
      _OnboardingRegionScreenState();
}

class _OnboardingRegionScreenState
    extends ConsumerState<OnboardingRegionScreen> {
  String _search = '';
  String? _saving;

  @override
  Widget build(BuildContext context) {
    final selected = ref.watch(selectedVolcanoProvider).asData?.value;

    return AtlasScaffold(
      appBar: AppHeader(
        title: 'Pilih gunung pantauan',
        showBackButton: Navigator.canPop(context),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        children: [
          Text('Wilayah pantauan', style: AppTextStyles.display),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Pantau status dan laporan gunung api berdasarkan data MAGMA Indonesia, PVMBG. Wero bukan kanal peringatan resmi PVMBG.',
            style: AppTextStyles.bodySecondary,
          ),
          const SizedBox(height: AppSpacing.base),
          TextField(
            decoration: const InputDecoration(
              hintText: 'Cari gunung atau kabupaten',
              prefixIcon: Icon(WeroIcons.search_rounded),
            ),
            onChanged: (value) => setState(() => _search = value.toLowerCase()),
          ),
          const SizedBox(height: AppSpacing.md),
          ref
              .watch(magmaVolcanoesProvider)
              .when(
                loading: () => const AppFeedbackCard(
                  kind: AppFeedbackKind.loading,
                  title: 'Memuat katalog gunung',
                  message: 'Mengambil daftar gunung pantauan dari server.',
                  compact: true,
                ),
                error: (_, _) => AppFeedbackCard(
                  kind: AppFeedbackKind.error,
                  title: 'Daftar belum tersedia',
                  message: 'Periksa koneksi atau coba lagi.',
                  onRetry: () => ref.invalidate(magmaVolcanoesProvider),
                  compact: true,
                ),
                data: (data) {
                  final items = data.items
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
                      for (final item in items)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: AppCard(
                            featured: item['code'] == selected,
                            onTap: _saving != null
                                ? null
                                : () async {
                                    final code = item['code'] as String;
                                    setState(() => _saving = code);
                                    try {
                                      await ref
                                          .read(
                                            selectedVolcanoProvider.notifier,
                                          )
                                          .select(code);
                                      if (context.mounted) {
                                        context.go(AppRoutes.activity);
                                      }
                                    } catch (_) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'Pilihan belum tersimpan. Coba lagi.',
                                                ),
                                              ),
                                            );
                                      }
                                    } finally {
                                      if (mounted) {
                                        setState(() => _saving = null);
                                      }
                                    }
                                  },
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: AppColors.peach,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: AppColors.navy),
                                  ),
                                  child: const Icon(
                                    WeroIcons.volcano_outlined,
                                    color: AppColors.orange,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item['name'] as String,
                                        style: AppTextStyles.cardTitle,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${item['regency']}, ${item['province']} · ${item['activityLabel']}',
                                        style: AppTextStyles.caption,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                if (_saving == item['code'])
                                  const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                else if (item['code'] == selected)
                                  const Icon(
                                    WeroIcons.check_circle_rounded,
                                    color: AppColors.navy,
                                  )
                                else
                                  const Icon(
                                    WeroIcons.chevron_right_rounded,
                                    color: AppColors.navy,
                                  ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
          const SizedBox(height: AppSpacing.sm),
          Center(
            child: TextButton(
              onPressed: () => context.go(AppRoutes.activity),
              child: const Text('Lanjut ke Beranda'),
            ),
          ),
        ],
      ),
    );
  }
}
