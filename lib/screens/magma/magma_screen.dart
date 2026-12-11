import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/providers/magma_providers.dart';
import '../../models/magma_data.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_bottom_navigation.dart';

const magmaCredit = 'MAGMA Indonesia, PVMBG';
const magmaDisclaimer = 'Wero bukan kanal peringatan resmi PVMBG.';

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
    final volcanoes = ref.watch(magmaVolcanoesProvider);
    final selected =
        widget.volcanoCode ?? ref.watch(selectedVolcanoProvider).asData?.value;
    return Scaffold(
      backgroundColor: AppColors.backgroundCream,
      appBar: AppBar(title: const Text('Pantauan MAGMA')),
      bottomNavigationBar: const AppBottomNavigation(
        currentTab: AtlasTab.explore,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(magmaVolcanoesProvider);
          if (selected != null) ref.invalidate(magmaReportsProvider(selected));
          await ref.read(magmaVolcanoesProvider.future);
        },
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              magmaCredit,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const Text(magmaDisclaimer),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Cari gunung atau wilayah',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) =>
                  setState(() => _search = value.toLowerCase()),
            ),
            const SizedBox(height: 12),
            volcanoes.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => Column(
                children: [
                  const Text(
                    'Pantauan belum tersedia. Periksa koneksi atau coba lagi.',
                  ),
                  TextButton(
                    onPressed: () => ref.invalidate(magmaVolcanoesProvider),
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
              data: (data) {
                final rows = data.items
                    .where(
                      (item) =>
                          (_search.isNotEmpty ||
                          selected == null ||
                          item['code'] == selected),
                    )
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
                    if (rows.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('Tidak ada gunung yang cocok.'),
                      ),
                    for (final item in rows)
                      Card(
                        child: ListTile(
                          selected: selected == item['code'],
                          title: Text(item['name'] as String),
                          subtitle: Text(
                            '${item['regency']}, ${item['province']}\n${item['activityLabel']}\nBerlaku sejak: ${item['statusSince'] ?? 'tidak tersedia'}',
                          ),
                          isThreeLine: true,
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () async {
                            try {
                              await ref
                                  .read(selectedVolcanoProvider.notifier)
                                  .select(item['code'] as String);
                            } catch (_) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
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
            if (selected != null) ...[
              const SizedBox(height: 20),
              const Text(
                'Laporan aktivitas',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              MagmaReports(code: selected, publicationId: widget.publicationId),
            ],
          ],
        ),
      ),
    );
  }
}

class MagmaTimestamp extends StatelessWidget {
  const MagmaTimestamp({super.key, required this.data});
  final MagmaData data;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Text(
      '${data.offline ? 'Offline · ' : ''}${data.stale ? 'Data tersimpan; pembaruan belum terkonfirmasi' : 'Salinan sinkronisasi MAGMA'}\nSinkronisasi terakhir: ${data.fetchedAt.toLocal()}',
      style: TextStyle(
        color: data.stale ? AppColors.awas : AppColors.textSecondary,
      ),
    ),
  );
}

class MagmaReports extends ConsumerWidget {
  const MagmaReports({super.key, required this.code, this.publicationId});
  final String code;
  final String? publicationId;
  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      (publicationId == null
              ? ref.watch(magmaReportsProvider(code))
              : ref.watch(magmaPublicationProvider(publicationId!)))
          .when(
            loading: () => const LinearProgressIndicator(),
            error: (_, _) => Column(
              children: [
                const Text('Laporan belum tersedia.'),
                TextButton(
                  onPressed: () => ref.invalidate(magmaReportsProvider(code)),
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
            data: (data) {
              final items = publicationId == null
                  ? data.items
                  : data.items
                        .where(
                          (item) =>
                              item['id'] ==
                              publicationId?.split(':').take(2).join(':'),
                        )
                        .toList();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MagmaTimestamp(data: data),
                  if (items.isEmpty)
                    const Text(
                      'Laporan ini belum tersedia di salinan tersimpan. Buka sumber resmi untuk arsip.',
                    ),
                  for (final report in items)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              report['title'] as String,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text('Tanggal laporan: ${report['publishedAt']}'),
                            Text(report['periodDescription'] as String? ?? ''),
                            Text(
                              'Status pada laporan: ${report['activityLabel']}',
                            ),
                            const Text('$magmaCredit\n$magmaDisclaimer'),
                            const SizedBox(height: 12),
                            Text(report['visual'] as String),
                            const SizedBox(height: 12),
                            const Text(
                              'Rekomendasi sumber',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            SelectableText(report['recommendation'] as String),
                            if (report['sourceUrl'] is String)
                              TextButton(
                                onPressed: () => launchUrl(
                                  Uri.parse(report['sourceUrl'] as String),
                                  mode: LaunchMode.externalApplication,
                                ),
                                child: const Text('Buka laporan asli'),
                              ),
                            TextButton(
                              onPressed: () => context.push('/guides'),
                              child: const Text('Panduan kesiapsiagaan'),
                            ),
                            TextButton(
                              onPressed: () => context.push('/evacuation'),
                              child: const Text('Posko dan bantuan SOS'),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          );
}
