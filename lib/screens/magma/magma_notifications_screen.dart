import '../../widgets/app_header.dart';
import '../../widgets/app_feedback.dart';
import '../../widgets/atlas_section_hero.dart';
import '../../widgets/cards/app_card.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/atlas_scaffold.dart';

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
  Widget build(BuildContext context, WidgetRef ref) => AtlasScaffold(
    appBar: const AppHeader(title: 'Pembaruan MAGMA'),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        const AtlasSectionHero(
          eyebrow: 'Inbox pantauan',
          title: 'Kabar gunung\npilihanmu.',
          description: 'Pembaruan publikasi MAGMA Indonesia/PVMBG. Wero bukan kanal peringatan resmi PVMBG.',
          icon: Icons.notifications_outlined,
        ),
        const SizedBox(height: 18),
        ref
            .watch(magmaInboxProvider)
            .when(
              loading: () => const AppFeedbackCard(
                kind: AppFeedbackKind.loading,
                title: 'Memuat pembaruan',
                message: 'Memeriksa inbox pantauanmu.',
                compact: true,
              ),
              error: (_, _) => AppFeedbackCard(
                kind: AppFeedbackKind.error,
                title: 'Pembaruan belum tersedia',
                message: 'Periksa koneksi lalu coba lagi.',
                onRetry: () => ref.invalidate(magmaInboxProvider),
              ),
              data: (rows) => rows.isEmpty
                  ? AppFeedbackCard(
                      kind: AppFeedbackKind.empty,
                      title: 'Inbox masih tenang',
                      message: 'Pilih gunung pantauan. Publikasi baru yang tersinkron akan muncul di sini.',
                      onSecondaryAction: () => context.push('/magma'),
                      secondaryActionLabel: 'Pilih gunung',
                    )
                  : Column(
                      children: [
                        for (final row in rows)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: AppCard(
                              onTap: () => context.push(
                                '/magma/${row['volcano_code']}?publication=${Uri.encodeComponent(row['publication_id'] as String)}',
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'PUBLIKASI MAGMA',
                                    style: AppTextStyles.badge,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    row['headline'] as String,
                                    style: AppTextStyles.cardTitle,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Diterima Wero: ${row['created_at']}',
                                    style: AppTextStyles.caption,
                                  ),
                                  const SizedBox(height: 10),
                                  const Row(
                                    children: [
                                      Expanded(
                                        child: Text('Buka salinan publikasi'),
                                      ),
                                      Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 18,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
      ],
    ),
  );
}
