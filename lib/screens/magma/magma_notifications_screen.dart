import '../../widgets/shared_notification_card.dart';
import '../../widgets/notification_event_card.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_header.dart';
import '../../widgets/app_feedback.dart';
import '../../widgets/atlas_section_hero.dart';
import '../../widgets/cards/app_card.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/atlas_scaffold.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wero/theme/wero_icons.dart';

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
          icon: WeroIcons.notifications_outlined,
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
                            child: _MagmaNotificationCard(row: row),
                          ),
                      ],
                    ),
            ),
      ],
    ),
  );
}

class _MagmaNotificationCard extends StatelessWidget {
  const _MagmaNotificationCard({required this.row});
  final Map<String, dynamic> row;

  @override
  Widget build(BuildContext context) {
    final router = GoRouter.of(context);
    final time = DateTime.tryParse(row['created_at']?.toString() ?? '');
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const WeroIconDisc(icon: WeroIcons.volcano_outlined),
            const SizedBox(width: 12),
            Expanded(
              child: Text('PUBLIKASI MAGMA', style: AppTextStyles.badge),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(row['headline'] as String, style: AppTextStyles.cardTitle),
        const SizedBox(height: 10),
        Text('Sumber: MAGMA Indonesia/PVMBG', style: AppTextStyles.caption),
        const SizedBox(height: 6),
        Text(
          'Diterima Wero: ${notificationTimeWib(time)}',
          style: AppTextStyles.caption,
        ),
      ],
    );
    return SharedNotificationCard(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            content,
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Buka detail publikasi',
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.orange,
                    ),
                  ),
                ),
                const Icon(WeroIcons.arrow_forward_rounded, size: 18),
              ],
            ),
          ],
        ),
      ),
      detailBuilder: (context, close) => AtlasScaffold(
        appBar: AppBar(
          title: const Text('Pembaruan MAGMA'),
          leading: IconButton(
            tooltip: 'Kembali ke inbox',
            onPressed: close,
            icon: const Icon(WeroIcons.arrow_back_rounded),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppCard(
                    featured: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        content,
                        const Divider(height: 30),
                        Text(
                          'Buka salinan publikasi untuk membaca laporan, waktu terbit, rekomendasi, dan status kesegaran data. Pembaruan ini tidak memicu sirine.',
                          style: AppTextStyles.bodySecondary,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: () {
                      final code = row['volcano_code']?.toString() ?? '';
                      final publication =
                          row['publication_id']?.toString() ?? '';
                      if (!RegExp(r'^[A-Z0-9]{2,10}$').hasMatch(code) ||
                          publication.isEmpty) {
                        return;
                      }
                      close();
                      router.go(
                        '/magma/$code?publication=${Uri.encodeComponent(publication)}',
                      );
                    },
                    icon: const Icon(WeroIcons.article_outlined),
                    label: const Text('Buka publikasi MAGMA'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton(
                    onPressed: close,
                    child: const Text('Kembali ke inbox'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
