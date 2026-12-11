import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/providers/magma_providers.dart';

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
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Pilih wilayah pantauan')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Pantau status dan laporan gunung api berdasarkan data MAGMA Indonesia, PVMBG.',
        ),
        const Text('Wero bukan kanal peringatan resmi PVMBG.'),
        TextField(
          decoration: const InputDecoration(
            labelText: 'Cari gunung atau kabupaten',
          ),
          onChanged: (value) => setState(() => _search = value.toLowerCase()),
        ),
        ref
            .watch(magmaVolcanoesProvider)
            .when(
              loading: () => const LinearProgressIndicator(),
              error: (_, _) => Column(
                children: [
                  const Text('Daftar belum tersedia.'),
                  TextButton(
                    onPressed: () => ref.invalidate(magmaVolcanoesProvider),
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
              data: (data) => Column(
                children: [
                  Text(
                    '${data.stale ? 'Data tersimpan' : 'Sinkronisasi'}: ${data.fetchedAt.toLocal()}',
                  ),
                  for (final item in data.items.where(
                    (item) =>
                        '${item['name']} ${item['regency']} ${item['province']}'
                            .toLowerCase()
                            .contains(_search),
                  ))
                    Card(
                      child: ListTile(
                        title: Text(item['name'] as String),
                        subtitle: Text(
                          '${item['regency']}, ${item['province']} ? ${item['activityLabel']}',
                        ),
                        trailing: _saving == item['code']
                            ? const CircularProgressIndicator()
                            : const Icon(Icons.chevron_right),
                        onTap: _saving != null
                            ? null
                            : () async {
                                setState(
                                  () => _saving = item['code'] as String,
                                );
                                try {
                                  await ref
                                      .read(selectedVolcanoProvider.notifier)
                                      .select(item['code'] as String);
                                  if (context.mounted) context.push('/login');
                                } catch (_) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Pilihan belum tersimpan. Coba lagi.',
                                        ),
                                      ),
                                    );
                                  }
                                } finally {
                                  if (mounted) setState(() => _saving = null);
                                }
                              },
                      ),
                    ),
                ],
              ),
            ),
        TextButton(
          onPressed: () => context.push('/login'),
          child: const Text('Masuk dan pilih wilayah nanti'),
        ),
      ],
    ),
  );
}
