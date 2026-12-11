import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/magma_providers.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../widgets/cards/app_card.dart';
import '../../../widgets/magma_status.dart';

class ConditionSummaryBanner extends ConsumerWidget {
  const ConditionSummaryBanner({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final code = ref.watch(selectedVolcanoProvider).asData?.value;
    final catalog = ref.watch(magmaVolcanoesProvider);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.volcano_outlined, color: AppColors.accentOrange),
              const SizedBox(width: 10),
              Expanded(
                child: Text('Pantauan MAGMA', style: AppTextStyles.screenTitle),
              ),
            ],
          ),
          const SizedBox(height: 14),
          catalog.when(
            loading: () => const LinearProgressIndicator(),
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
                      'Pilih gunung untuk membaca status dan rekomendasi dari sumber resmi.',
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
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              FilledButton.icon(
                onPressed: () =>
                    context.push(code == null ? '/magma' : '/magma/$code'),
                icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                label: Text(code == null ? 'Pilih gunung' : 'Lihat laporan'),
              ),
              if (code != null)
                TextButton(
                  onPressed: () => context.push('/magma'),
                  child: const Text('Ganti pantauan'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
