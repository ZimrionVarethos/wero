import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wero/theme/wero_icons.dart';

import '../../core/providers/magma_providers.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/app_feedback.dart';
import '../../widgets/cards/app_card.dart';
import '../../widgets/magma_status.dart';

class MagmaReports extends ConsumerWidget {
  const MagmaReports({super.key, required this.code, this.publicationId});
  final String code;
  final String? publicationId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reports = publicationId == null
        ? ref.watch(magmaReportsProvider(code))
        : ref.watch(magmaPublicationProvider(publicationId!));
    return reports.when(
      loading: () => const AppFeedbackCard(
        kind: AppFeedbackKind.loading,
        title: 'Memuat laporan',
        message: 'Menyiapkan laporan resmi beserta sumbernya.',
        compact: true,
      ),
      error: (_, _) => AppFeedbackCard(
        kind: AppFeedbackKind.error,
        title: 'Laporan belum tersedia',
        message: 'Coba lagi ketika terhubung.',
        onRetry: () {
          if (publicationId == null) {
            ref.invalidate(magmaReportsProvider(code));
          } else {
            ref.invalidate(magmaPublicationProvider(publicationId!));
          }
        },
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
              const AppFeedbackCard(
                kind: AppFeedbackKind.empty,
                title: 'Arsip belum tersedia',
                message: 'Laporan ini belum tersedia di salinan tersimpan. Periksa sumber resmi untuk arsip.',
              ),
            for (final report in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        magmaCredit.toUpperCase(),
                        style: AppTextStyles.badge.copyWith(
                          color: AppColors.accentOrange,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        report['title'] as String,
                        style: AppTextStyles.screenTitle,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tanggal laporan: ${report['publishedAt']}',
                        style: AppTextStyles.caption,
                      ),
                      if ((report['periodDescription'] as String? ?? '')
                          .isNotEmpty)
                        Text(
                          report['periodDescription'] as String,
                          style: AppTextStyles.bodySecondary,
                        ),
                      const SizedBox(height: 12),
                      MagmaActivityLabel(
                        label: report['activityLabel'] as String,
                        level: report['activityLevel'] as int,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        report['visual'] as String,
                        style: AppTextStyles.body,
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF0E1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Rekomendasi sumber',
                              style: AppTextStyles.cardTitle,
                            ),
                            const SizedBox(height: 8),
                            SelectableText(
                              report['recommendation'] as String,
                              style: AppTextStyles.body,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (report['sourceUrl'] is String)
                        OutlinedButton.icon(
                          onPressed: () => launchUrl(
                            Uri.parse(report['sourceUrl'] as String),
                            mode: LaunchMode.externalApplication,
                          ),
                          icon: const Icon(WeroIcons.open_in_new_rounded, size: 16),
                          label: const Text('Buka laporan asli'),
                        ),
                      Wrap(
                        spacing: 8,
                        children: [
                          TextButton(
                            onPressed: () =>
                                context.push('/belajar/gunung-api'),
                            child: const Text('Belajar mitigasi'),
                          ),
                          TextButton(
                            onPressed: () => context.push('/evacuation'),
                            child: const Text('Posko dan SOS'),
                          ),
                        ],
                      ),
                      Text(magmaDisclaimer, style: AppTextStyles.caption),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
