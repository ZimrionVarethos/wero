import '../widgets/atlas_section_hero.dart';
import '../widgets/volcano_tour_entry.dart';
import '../widgets/atlas_scaffold.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/providers/operations_providers.dart';
import '../models/disaster_event.dart';
import '../routing/app_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../widgets/app_bottom_navigation.dart';
import '../widgets/app_header.dart';
import '../widgets/app_feedback.dart';

class ExploreScreen extends ConsumerWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync = ref.watch(disasterEventsProvider);

    return AtlasScaffold(
      backgroundColor: AppColors.backgroundCream,
      appBar: const AppHeader(showBackButton: false),
      bottomNavigationBar: const AppBottomNavigation(
        currentTab: AtlasTab.explore,
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(disasterEventsProvider),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pagePadding,
            AppSpacing.sm,
            AppSpacing.pagePadding,
            AppSpacing.xxl,
          ),
          children: [
            const AtlasSectionHero(
              eyebrow: 'Jelajah Wero',
              title: 'Baca kabar.\nKenali lingkungan.',
              description: 'Laporan bersumber dan ruang belajar untuk membantu warga bersiap.',
              icon: Icons.explore_outlined,
            ),
            const SizedBox(height: AppSpacing.lg),
            _sectionHeading(
              'Pembaruan terbaru',
              'Sumber dan waktu selalu terlihat.',
            ),
            const SizedBox(height: AppSpacing.sm),
            _LocalAction(
              icon: Icons.landscape_outlined,
              title: 'Pantauan MAGMA',
              subtitle: 'Status dan rekomendasi gunung api dari PVMBG',
              onTap: () => context.push('/magma'),
            ),
            const SizedBox(height: AppSpacing.sm),
            eventsAsync.when(
              loading: () => const AppFeedbackCard(
                kind: AppFeedbackKind.loading,
                title: 'Mengambil kabar terbaru',
                message: 'Memeriksa buletin dari sumber resmi.',
                compact: true,
              ),
              error: (_, _) => _BulletinEmptyState(
                kind: AppFeedbackKind.error,
                title: 'Buletin belum dapat dimuat',
                detail: 'Periksa koneksi atau coba lagi sebentar.',
                onRetry: () => ref.invalidate(disasterEventsProvider),
                onOffline: () => context.push<void>(
                  AppRoutes.connectionLost,
                  extra: () => ref.invalidate(disasterEventsProvider),
                ),
              ),
              data: (events) {
                if (events.isEmpty) {
                  return const _BulletinEmptyState(
                    kind: AppFeedbackKind.empty,
                    title: 'Belum ada buletin resmi',
                    detail: 'Pembaruan akan tampil di sini saat sumber resmi terhubung.',
                  );
                }
                return Column(
                  children: [
                    for (var index = 0; index < events.length; index++) ...[
                      _BulletinCard(
                        event: events[index],
                        featured: index == 0,
                        onTap: () =>
                            _showBulletinDetails(context, events[index]),
                      ),
                      if (index < events.length - 1)
                        const SizedBox(height: AppSpacing.sm),
                    ],
                  ],
                );
              },
            ),
            const SizedBox(height: AppSpacing.xl),
            const VolcanoTourEntry(),
            const SizedBox(height: AppSpacing.xl),
            _sectionHeading(
              'Bersiap di desa',
              'Lanjutkan informasi dengan langkah lokal.',
            ),
            const SizedBox(height: AppSpacing.sm),
            _LocalAction(
              icon: Icons.map_outlined,
              title: 'Buka peta desa',
              subtitle: 'Lihat posko dan titik kumpul',
              onTap: () => context.push(AppRoutes.evacuation),
            ),
            const SizedBox(height: AppSpacing.xs),
            _LocalAction(
              icon: Icons.menu_book_outlined,
              title: 'Panduan kesiapsiagaan',
              subtitle: 'Langkah yang bisa disiapkan warga',
              onTap: () => context.push(AppRoutes.guides),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Isi buletin mengikuti sumber resmi. Wero menampilkan ulang informasi dan tidak menetapkan level bahaya sendiri.',
              style: AppTextStyles.caption,
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeading(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.sectionTitle),
        const SizedBox(height: AppSpacing.xs),
        Text(subtitle, style: AppTextStyles.caption),
      ],
    );
  }

  void _showBulletinDetails(BuildContext context, DisasterEvent event) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.backgroundCream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => _BulletinDetails(event: event),
    );
  }
}

class _BulletinCard extends StatelessWidget {
  const _BulletinCard({
    required this.event,
    required this.featured,
    required this.onTap,
  });

  final DisasterEvent event;
  final bool featured;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final severityColor = _severityColor(event.severity);
    return Material(
      color: AppColors.surfaceWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(featured ? 22 : 16),
        side: BorderSide(
          color: featured ? AppColors.primaryNavy : AppColors.borderNeutral,
          width: featured ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.base),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      event.source.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.badge.copyWith(
                        color: AppColors.mutedText,
                        letterSpacing: 0.7,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _SeverityMark(label: event.severity, color: severityColor),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                event.headline,
                maxLines: featured ? 4 : 3,
                overflow: TextOverflow.ellipsis,
                style:
                    (featured
                            ? AppTextStyles.screenTitle
                            : AppTextStyles.cardTitle)
                        .copyWith(height: 1.2),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${event.disasterType} · ${_formatDate(event.occurredAt)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption,
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: AppColors.primaryNavy,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SeverityMark extends StatelessWidget {
  const _SeverityMark({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        child: Text(
          label,
          style: AppTextStyles.badge.copyWith(color: color, letterSpacing: 0),
        ),
      ),
    );
  }
}

class _BulletinEmptyState extends StatelessWidget {
  const _BulletinEmptyState({
    required this.kind,
    required this.title,
    required this.detail,
    this.onRetry,
    this.onOffline,
  });

  final AppFeedbackKind kind;
  final String title;
  final String detail;
  final VoidCallback? onRetry;
  final VoidCallback? onOffline;

  @override
  Widget build(BuildContext context) {
    return AppFeedbackCard(
      kind: kind,
      title: title,
      message: detail,
      onRetry: onRetry,
      retryLabel: 'Coba lagi',
      onSecondaryAction: onOffline,
      secondaryActionLabel: onOffline == null ? null : 'Opsi offline',
      compact: true,
    );
  }
}

class _LocalAction extends StatelessWidget {
  const _LocalAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceWhite,
      borderRadius: BorderRadius.circular(16),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: AppColors.primaryNavy),
        title: Text(title, style: AppTextStyles.cardTitle),
        subtitle: Text(subtitle, style: AppTextStyles.caption),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}

class _BulletinDetails extends StatelessWidget {
  const _BulletinDetails({required this.event});

  final DisasterEvent event;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.base,
          AppSpacing.xl,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderNeutral,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(event.source.toUpperCase(), style: AppTextStyles.badge),
            const SizedBox(height: AppSpacing.sm),
            Text(event.headline, style: AppTextStyles.screenTitle),
            const SizedBox(height: AppSpacing.md),
            Text('${event.disasterType} · ${_formatDate(event.occurredAt)}'),
            const SizedBox(height: AppSpacing.sm),
            _SeverityMark(
              label: event.severity,
              color: _severityColor(event.severity),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (event.sourceUrl != null && event.sourceUrl!.isNotEmpty)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _openSource(context, event.sourceUrl!),
                  icon: const Icon(Icons.open_in_new_rounded),
                  label: const Text('Buka laporan sumber'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _openSource(BuildContext context, String sourceUrl) async {
    final uri = Uri.tryParse(sourceUrl);
    if (uri == null ||
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Laporan sumber belum bisa dibuka.')),
        );
      }
    }
  }
}

Color _severityColor(String severity) => switch (severity.toUpperCase()) {
  'AWAS' => AppColors.awas,
  'SIAGA' => AppColors.siaga,
  'WASPADA' => AppColors.waspada,
  _ => AppColors.info,
};

String _formatDate(DateTime? date) {
  if (date == null) return 'Waktu belum tersedia';
  final localDate = date.toLocal();
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  return '${localDate.day} ${months[localDate.month - 1]} ${localDate.year}';
}
