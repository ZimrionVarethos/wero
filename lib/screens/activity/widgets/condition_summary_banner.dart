import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wero/theme/wero_icons.dart';

import '../../../core/providers/magma_providers.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_text_styles.dart';
import '../../../widgets/atlas_primary_button.dart';
import '../../../widgets/cards/app_card.dart';
import '../../../widgets/magma_status.dart';

class ConditionSummaryBanner extends ConsumerWidget {
  const ConditionSummaryBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final code = ref.watch(selectedVolcanoProvider).asData?.value;
    final catalog = ref.watch(magmaVolcanoesProvider);

    return AppCard(
      featured: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.peach,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.navy, width: 1),
                ),
                child: const Icon(
                  WeroIcons.volcano_outlined,
                  color: AppColors.orange,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Kabar Gunung · MAGMA',
                  style: AppTextStyles.screenTitle,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          catalog.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: LinearProgressIndicator(),
            ),
            error: (_, _) => Text(
              'Pantauan belum tersedia. Periksa koneksi atau coba lagi.',
              style: AppTextStyles.bodySecondary,
            ),
            data: (data) {
              final volcano = data.items
                  .where((item) => item['code'] == code)
                  .firstOrNull;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    volcano == null
                        ? 'Gunung mana yang ingin dipantau?'
                        : volcano['name'] as String,
                    style: AppTextStyles.cardTitle,
                  ),
                  const SizedBox(height: 8),
                  if (volcano == null)
                    Text(
                      'Pilih gunung dari katalog MAGMA untuk membaca status dan rekomendasi bersumber.',
                      style: AppTextStyles.bodySecondary,
                    )
                  else ...[
                    MagmaActivityLabel(
                      label: volcano['activityLabel'] as String,
                      level: volcano['activityLevel'] as int,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Berlaku sejak: ${volcano['statusSince'] ?? 'tidak tersedia'}',
                      style: AppTextStyles.caption,
                    ),
                  ],
                  MagmaTimestamp(data: data),
                ],
              );
            },
          ),
          Text('$magmaCredit. $magmaDisclaimer', style: AppTextStyles.caption),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AtlasPrimaryButton(
                label: code == null ? 'Pilih gunung' : 'Lihat laporan',
                onPressed: () =>
                    context.push(code == null ? '/magma' : '/magma/$code'),
              ),
              if (code != null)
                WeroSecondaryButton(
                  label: 'Ganti pantauan',
                  onPressed: () => context.push('/magma'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
