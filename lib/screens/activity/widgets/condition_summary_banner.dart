import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/magma_providers.dart';

class ConditionSummaryBanner extends ConsumerWidget {
  const ConditionSummaryBanner({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final code = ref.watch(selectedVolcanoProvider).asData?.value;
    final catalog = ref.watch(magmaVolcanoesProvider);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pantauan wilayah',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            catalog.when(
              loading: () => const LinearProgressIndicator(),
              error: (_, _) => const Text(
                'Pantauan belum tersedia. Periksa koneksi atau coba lagi.',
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
                          ? 'Pilih gunung dan wilayah pantauan'
                          : '${volcano['name']} ? ${volcano['activityLabel']}',
                    ),
                    Text(
                      'Berlaku sejak: ${volcano?['statusSince'] ?? 'tidak tersedia'}',
                    ),
                    Text(
                      '${data.stale ? 'Data tersimpan; pembaruan belum terkonfirmasi' : 'Sinkronisasi MAGMA'} ? ${data.fetchedAt.toLocal()}',
                    ),
                  ],
                );
              },
            ),
            const Text(
              'MAGMA Indonesia, PVMBG. Wero bukan kanal peringatan resmi PVMBG.',
            ),
            TextButton(
              onPressed: () =>
                  context.push(code == null ? '/magma' : '/magma/$code'),
              child: const Text('Lihat laporan dan rekomendasi'),
            ),
            TextButton(
              onPressed: () => context.push('/magma'),
              child: const Text('Pilih atau ganti wilayah pantauan'),
            ),
          ],
        ),
      ),
    );
  }
}
