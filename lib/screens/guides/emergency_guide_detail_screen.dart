import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wero/theme/wero_icons.dart';

import '../../core/config/app_config.dart';
import '../../models/emergency_guide.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/phone_launcher.dart';
import '../../widgets/app_header.dart';
import '../../widgets/atlas_scaffold.dart';
import '../../widgets/cards/app_card.dart';

class EmergencyGuideDetailScreen extends StatelessWidget {
  const EmergencyGuideDetailScreen({super.key, required this.guide});

  final EmergencyGuide guide;

  static const routeName = '/guides/detail';

  @override
  Widget build(BuildContext context) {
    return AtlasScaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppHeader(title: guide.title),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeaderCard(),
            const SizedBox(height: AppSpacing.md),
            if (guide.emergencyNumbers.isNotEmpty) ...[
              _buildHotlinesCard(context),
              const SizedBox(height: AppSpacing.md),
            ],
            ...guide.phases.map(_buildPhaseSection),
            _buildSourcesCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildSourcesCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Sumber dan versi materi', style: AppTextStyles.cardTitle),
          const SizedBox(height: 8),
          Text(
            guide.sources.isEmpty
                ? 'Materi tambahan lama. Rujukan dan pemeriksaan editorial belum tersedia.'
                : 'Ringkasan edukasi Wero berdasarkan rujukan berikut. Ikuti rekomendasi resmi dan arahan petugas setempat.',
            style: AppTextStyles.bodySecondary,
          ),
          if (guide.reviewedAt != null) ...[
            const SizedBox(height: 8),
            Text(
              'Diperiksa editorial: ${guide.reviewedAt} · Versi ${guide.revision}',
              style: AppTextStyles.caption,
            ),
          ],
          for (final source in guide.sources)
            TextButton.icon(
              onPressed: () => launchUrl(
                Uri.parse(source.url),
                mode: LaunchMode.externalApplication,
              ),
              icon: const Icon(WeroIcons.open_in_new_rounded, size: 16),
              label: Text(source.label),
            ),
          if (guide.learningSlug != null)
            OutlinedButton.icon(
              onPressed: () => launchUrl(
                Uri.parse(
                  '${AppConfig.webBackendUrl}/belajar/${guide.learningSlug}#latihan',
                ),
                mode: LaunchMode.externalApplication,
              ),
              icon: const Icon(WeroIcons.quiz_outlined, size: 18),
              label: const Text('Latihan pemahaman di web'),
            ),
          const SizedBox(height: 6),
          Text(
            'Bacaan tersedia offline. Tautan sumber dan latihan web memerlukan internet. Materi ini tidak memuat status bahaya terkini.',
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard() {
    return AppCard(
      featured: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.peach,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.navy),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      WeroIcons.offline_pin_outlined,
                      size: 14,
                      color: AppColors.orange,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Tersimpan Offline',
                      style: AppTextStyles.badge.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
              Text(guide.categoryLabel, style: AppTextStyles.caption),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(guide.title, style: AppTextStyles.display),
          const SizedBox(height: 6),
          Text(guide.summary, style: AppTextStyles.bodySecondary),
        ],
      ),
    );
  }

  Widget _buildHotlinesCard(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const WeroIconDisc(
                icon: WeroIcons.phone_in_talk_outlined,
                peach: true,
                size: 36,
                iconSize: 18,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Kontak Darurat Terkait',
                  style: AppTextStyles.cardTitle,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: guide.emergencyNumbers.map((hotline) {
              return OutlinedButton.icon(
                onPressed: () => PhoneLauncher.launchPhone(
                  context,
                  hotline,
                  label: 'Layanan Darurat',
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(44, 42),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                ),
                icon: const Icon(
                  WeroIcons.call_outlined,
                  size: 16,
                  color: AppColors.orange,
                ),
                label: Text(hotline, style: AppTextStyles.label),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPhaseSection(GuidePhase phase) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  WeroIcons.check_circle_outline_rounded,
                  size: 19,
                  color: AppColors.orange,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    phase.phaseName,
                    style: AppTextStyles.screenTitle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            const Divider(height: 1, color: AppColors.line),
            const SizedBox(height: AppSpacing.sm),
            ...phase.instructions.asMap().entries.map((entry) {
              final index = entry.key + 1;
              final instruction = entry.value;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.peach,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.navy),
                      ),
                      child: Text(
                        '$index',
                        style: AppTextStyles.badge.copyWith(fontSize: 11),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm + 2),
                    Expanded(
                      child: Text(instruction, style: AppTextStyles.body),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
