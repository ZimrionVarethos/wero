import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wero/theme/wero_icons.dart';

import '../core/providers/operations_providers.dart';
import '../models/disaster_event.dart';
import '../routing/app_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../widgets/app_bottom_navigation.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_header.dart';
import '../widgets/atlas_primary_button.dart';
import '../widgets/atlas_scaffold.dart';
import '../widgets/atlas_section_hero.dart';
import '../widgets/cards/app_card.dart';
import '../widgets/volcano_tour_entry.dart';
import '../widgets/icons/solar_icon.dart';

class ExploreScreen extends ConsumerWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync = ref.watch(disasterEventsProvider);

    return AtlasScaffold(
      backgroundColor: AppColors.canvas,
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
            AppSpacing.base,
            AppSpacing.pagePadding,
            AppSpacing.xxl,
          ),
          children: [
            const AtlasSectionHero(
              eyebrow: 'Jelajah Wero',
              title: 'Baca kabar.\nKenali lingkungan.',
              description: 'Laporan bersumber dan ruang belajar untuk membantu warga bersiap.',
              icon: WeroIcons.explore_outlined,
            ),
            const SizedBox(height: AppSpacing.lg),
            _sectionHeading(
              'Pembaruan terbaru',
              'Sumber dan waktu selalu terlihat.',
            ),
            const SizedBox(height: AppSpacing.md),
            _LocalAction(
              icon: 'mountain',
              featured: true,
              title: 'Kabar Gunung · MAGMA',
              subtitle: 'Status dan rekomendasi gunung api dari PVMBG',
              onTap: () => context.push('/magma'),
            ),
            const SizedBox(height: AppSpacing.md),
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
                        const SizedBox(height: AppSpacing.md),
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
            const SizedBox(height: AppSpacing.md),
            _LocalAction(
              icon: 'map',
              title: 'Buka peta bantuan',
              subtitle: 'Lihat posko dan titik kumpul',
              onTap: () => context.push(AppRoutes.evacuation),
            ),
            const SizedBox(height: AppSpacing.md),
            _LocalAction(
              icon: 'guide',
              title: 'Panduan kesiapsiagaan',
              subtitle: 'Langkah yang bisa disiapkan warga',
              onTap: () => context.push(AppRoutes.guides),
            ),
            const SizedBox(height: AppSpacing.base),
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
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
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
    return AppCard(
      featured: featured,
      onTap: onTap,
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
                    color: AppColors.muted,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              _SeverityMark(label: event.severity, color: severityColor),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            event.headline,
            maxLines: featured ? 4 : 3,
            overflow: TextOverflow.ellipsis,
            style:
                (featured ? AppTextStyles.screenTitle : AppTextStyles.cardTitle)
                    .copyWith(height: 1.25),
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
              const SolarIcon(
                'chevron',
                size: 20,
                color: AppColors.navy,
              ),
            ],
          ),
        ],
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
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
    this.featured = false,
  });

  final String icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool featured;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      featured: featured,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: featured ? AppColors.peach : AppColors.canvas,
              shape: BoxShape.circle,
              border: Border.all(
                color: featured ? AppColors.navy : AppColors.line,
              ),
            ),
            child: SolarIcon(
              icon,
              size: 20,
              color: featured ? AppColors.orange : AppColors.navy,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.cardTitle),
                const SizedBox(height: 4),
                Text(subtitle, style: AppTextStyles.caption),
              ],
            ),
          ),
          const SolarIcon(
            'chevron',
            color: AppColors.navy,
            size: 22,
          ),
        ],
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
                child: WeroSecondaryButton(
                  label: 'Buka laporan sumber',
                  icon: WeroIcons.open_in_new_rounded,
                  onPressed: () => _openSource(context, event.sourceUrl!),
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
