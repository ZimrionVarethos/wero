import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/providers/mitigation_video_providers.dart';
import '../../models/mitigation_video.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/app_header.dart';
import '../../widgets/atlas_scaffold.dart';
import '../../widgets/atlas_section_hero.dart';
import '../../widgets/cards/app_card.dart';
import '../../widgets/mitigation_video_player.dart';

class MitigationVideoScreen extends ConsumerStatefulWidget {
  const MitigationVideoScreen({super.key, this.playerBuilder});
  final Widget Function(MitigationVideo video)? playerBuilder;

  @override
  ConsumerState<MitigationVideoScreen> createState() =>
      _MitigationVideoScreenState();
}

class _MitigationVideoScreenState extends ConsumerState<MitigationVideoScreen> {
  bool _showPlayer = false;

  void _refresh() {
    setState(() => _showPlayer = false);
    ref.invalidate(mitigationVideoProvider);
  }

  Future<void> _openYoutube(MitigationVideo video) async {
    var opened = false;
    try {
      opened = await launchUrl(
        video.watchUri,
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {}
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('YouTube belum dapat dibuka. Coba lagi.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => AtlasScaffold(
    appBar: AppHeader(
      title: 'Video mitigasi',
      showBackButton: Navigator.canPop(context),
      actions: [
        IconButton(
          tooltip: 'Muat ulang video',
          onPressed: _refresh,
          icon: const Icon(Icons.refresh_rounded),
        ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        const AtlasSectionHero(
          eyebrow: 'RUANG BELAJAR · VIDEO',
          title: 'Lihat, pahami,\nsiapkan langkah.',
          description: 'Tonton materi pilihan untuk melengkapi kesiapsiagaanmu. Video membutuhkan koneksi internet.',
          imageAsset: 'assets/images/atlas/landscape-banner.webp',
        ),
        const SizedBox(height: 20),
        ref
            .watch(mitigationVideoProvider)
            .when(
              loading: () => _videoCard(
                title: 'Menyiapkan video',
                description: 'Memeriksa video yang tersedia.',
                loading: true,
              ),
              error: (_, _) => _videoCard(
                title: 'Video belum dapat dimuat',
                description: 'Periksa koneksi lalu coba lagi. Materi belajar tersimpan tetap bisa dibaca.',
                retry: true,
              ),
              data: (video) => video == null
                  ? _videoCard(
                      title: 'Video mitigasi segera hadir',
                      description: 'Materi video sedang disiapkan. Sambil menunggu, lanjutkan ke panduan belajar di bawah.',
                    )
                  : _videoCard(
                      title: 'Video belajar pilihan',
                      description: 'Tekan putar pada pemutar YouTube untuk menonton. Cocokkan informasi dengan sumber resmi dan arahan petugas.',
                      video: video,
                    ),
            ),
        const SizedBox(height: 24),
        AppCard(
          featured: true,
          onTap: () => context.push('/belajar/gunung-api'),
          child: _linkContent(
            Icons.menu_book_outlined,
            'Lanjut belajar tanpa video',
            'Baca panduan gunung api beserta sumber dan kuisnya.',
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          featured: true,
          onTap: () => context.push('/magma'),
          child: _linkContent(
            Icons.volcano_outlined,
            'Cek pembaruan resmi',
            'Laporan dan rekomendasi gunung api dari MAGMA Indonesia, PVMBG.',
          ),
        ),
      ],
    ),
  );

  Widget _linkContent(IconData icon, String title, String description) => Row(
    children: [
      WeroIconDisc(icon: icon),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTextStyles.cardTitle),
            const SizedBox(height: 6),
            Text(description, style: AppTextStyles.caption),
          ],
        ),
      ),
      const SizedBox(width: 8),
      const Icon(Icons.chevron_right_rounded, color: AppColors.navy),
    ],
  );

  Widget _videoCard({
    required String title,
    required String description,
    MitigationVideo? video,
    bool loading = false,
    bool retry = false,
  }) => AppCard(
    featured: true,
    padding: EdgeInsets.zero,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadius.card - 1),
          ),
          child: video != null && _showPlayer
              ? widget.playerBuilder?.call(video) ??
                    MitigationVideoPlayer(key: ValueKey(video.id), video: video)
              : AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'assets/images/atlas/landscape-banner.webp',
                        fit: BoxFit.cover,
                        excludeFromSemantics: true,
                      ),
                      const ColoredBox(color: Color(0x66071B2B)),
                      Center(
                        child: loading
                            ? const CircularProgressIndicator(
                                color: AppColors.onHero,
                              )
                            : video != null
                            ? FilledButton.icon(
                                onPressed: () =>
                                    setState(() => _showPlayer = true),
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.peach,
                                  foregroundColor: AppColors.navy,
                                ),
                                icon: const Icon(Icons.play_arrow_rounded),
                                label: const Text('Muat video YouTube'),
                              )
                            : const Icon(
                                Icons.ondemand_video_rounded,
                                color: AppColors.onHero,
                                size: 44,
                              ),
                      ),
                    ],
                  ),
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: AppTextStyles.cardTitle),
              const SizedBox(height: 8),
              Text(description, style: AppTextStyles.bodySecondary),
              if (retry) ...[
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: _refresh,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Coba lagi'),
                ),
              ],
              if (video != null) ...[
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () => _openYoutube(video),
                  icon: const Icon(Icons.open_in_new_rounded, size: 18),
                  label: const Text('Buka di YouTube'),
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}
