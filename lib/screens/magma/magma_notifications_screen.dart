import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/supabase_providers.dart';

final magmaInboxProvider =
    StreamProvider.autoDispose<List<Map<String, dynamic>>>((ref) async* {
      final client = ref.watch(supabaseClientProvider);
      final user = ref.watch(currentUserProvider);
      var disposed = false;
      ref.onDispose(() => disposed = true);
      if (client == null || user == null) {
        yield [];
        return;
      }
      while (!disposed) {
        yield await client
            .from('magma_notifications')
            .select()
            .eq('user_id', user.id)
            .order('created_at', ascending: false)
            .limit(30);
        await Future<void>.delayed(const Duration(seconds: 20));
      }
    });

class MagmaNotificationsScreen extends ConsumerWidget {
  const MagmaNotificationsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Pembaruan MAGMA')),
    body: ref
        .watch(magmaInboxProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: TextButton(
              onPressed: () => ref.invalidate(magmaInboxProvider),
              child: const Text('Pembaruan belum tersedia. Coba lagi'),
            ),
          ),
          data: (rows) => rows.isEmpty
              ? const Center(
                  child: Text('Belum ada pembaruan untuk wilayah pantauan.'),
                )
              : ListView(
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'MAGMA Indonesia, PVMBG. Wero bukan kanal peringatan resmi PVMBG.',
                      ),
                    ),
                    for (final row in rows)
                      ListTile(
                        title: Text(row['headline'] as String),
                        subtitle: Text('Diterima Wero: ${row['created_at']}'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push(
                          '/magma/${row['volcano_code']}?publication=${Uri.encodeComponent(row['publication_id'] as String)}',
                        ),
                      ),
                  ],
                ),
        ),
  );
}
