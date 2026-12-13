import '../../widgets/atlas_scaffold.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wero/theme/wero_icons.dart';

import '../../services/evacuation_cache_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/atlas_primary_button.dart';

enum AppSystemState { notFound, connectionLost }

class AppStateScreen extends StatelessWidget {
  const AppStateScreen({super.key, required this.state, this.onRetry});

  final AppSystemState state;
  final VoidCallback? onRetry;

  bool get _isOffline => state == AppSystemState.connectionLost;

  @override
  Widget build(BuildContext context) {
    return AtlasScaffold(
      backgroundColor: AppColors.backgroundCream,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pagePadding,
              AppSpacing.base,
              AppSpacing.pagePadding,
              AppSpacing.xl,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 48,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.asset(
                    'assets/images/atlas/wordmark.webp',
                    width: 90,
                    semanticLabel: 'Wero',
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  _RecoveryIllustration(state: state),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    _isOffline ? 'Koneksi terputus' : 'Halaman ini tersesat',
                    style: AppTextStyles.display.copyWith(fontSize: 30),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    _isOffline
                        ? 'Tera belum bisa menjangkau kabar terbaru. Coba lagi saat jaringan kembali, atau buka peta yang sudah tersimpan.'
                        : 'Alamat ini tidak ditemukan. Kita bisa kembali ke tempat aman dari sini.',
                    style: AppTextStyles.bodySecondary.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  if (_isOffline)
                    _OfflineActions(onRetry: onRetry)
                  else
                    _NotFoundActions(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RecoveryIllustration extends StatelessWidget {
  const _RecoveryIllustration({required this.state});

  final AppSystemState state;

  @override
  Widget build(BuildContext context) {
    final isNotFound = state == AppSystemState.notFound;
    return Container(
      height: 258,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFFDCE5EF),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.primaryNavy, width: 1.4),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2412263F),
            blurRadius: 0,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(
            top: -94,
            right: -48,
            child: Container(
              width: 226,
              height: 226,
              decoration: const BoxDecoration(
                color: Color(0xFFB9CBD9),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: -35,
            bottom: -95,
            child: Container(
              width: 320,
              height: 180,
              decoration: BoxDecoration(
                color: const Color(0xFFA1B7C8),
                borderRadius: BorderRadius.circular(150),
              ),
            ),
          ),
          if (isNotFound)
            Positioned(
              left: 18,
              top: 38,
              child: Transform.rotate(
                angle: -0.065,
                child: Container(
                  width: 150,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.md,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWhite,
                    border: Border.all(color: AppColors.primaryNavy, width: 2),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.primaryNavy,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'JALUR WERO',
                        style: AppTextStyles.badge.copyWith(
                          color: AppColors.mutedText,
                        ),
                      ),
                      Text(
                        '404',
                        style: AppTextStyles.display.copyWith(fontSize: 44),
                      ),
                      Text('Jalan buntu', style: AppTextStyles.caption),
                    ],
                  ),
                ),
              ),
            )
          else
            Positioned(
              left: 20,
              top: 46,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceWhite,
                  border: Border.all(color: AppColors.primaryNavy, width: 1.5),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      WeroIcons.wifi_off_rounded,
                      color: AppColors.primaryNavy,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text('MODE OFFLINE', style: AppTextStyles.badge),
                  ],
                ),
              ),
            ),
          Positioned(
            right: 4,
            bottom: 0,
            child: Image.asset(
              isNotFound
                  ? 'assets/images/atlas/tera.webp'
                  : 'assets/images/atlas/tera-pandu.webp',
              height: 204,
              fit: BoxFit.contain,
              semanticLabel: isNotFound
                  ? 'Tera mengintip dari papan penunjuk jalan buntu'
                  : 'Tera menunjukkan jalan saat koneksi terputus',
            ),
          ),
          Positioned(
            left: 22,
            bottom: 18,
            child: Row(
              children: [
                Container(
                  width: 9,
                  height: 9,
                  decoration: const BoxDecoration(
                    color: AppColors.accentOrange,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  isNotFound ? 'Cari jalur kembali' : 'Peta jika sudah diunduh',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.primaryNavy,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NotFoundActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final canGoBack = context.canPop();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AtlasPrimaryButton(
          label: 'Ke beranda',
          onPressed: () => context.go('/activity'),
        ),
        if (canGoBack) ...[
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: () => context.pop(),
            icon: const Icon(WeroIcons.arrow_back_rounded),
            label: const Text('Kembali'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primaryNavy,
              minimumSize: const Size.fromHeight(50),
              side: const BorderSide(color: AppColors.primaryNavy),
              shape: const StadiumBorder(),
            ),
          ),
        ],
      ],
    );
  }
}

class _OfflineActions extends StatelessWidget {
  const _OfflineActions({this.onRetry});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AtlasPrimaryButton(
          label: 'Coba lagi',
          onPressed: () {
            onRetry?.call();
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/activity');
            }
          },
        ),
        const SizedBox(height: AppSpacing.sm),
        FutureBuilder<bool>(
          future: const EvacuationCacheService().isOfflineMapDownloaded(),
          builder: (context, snapshot) {
            if (snapshot.data != true) return const SizedBox.shrink();
            return OutlinedButton.icon(
              onPressed: () => context.go('/evacuation'),
              icon: const Icon(WeroIcons.map_outlined),
              label: const Text('Buka peta tersimpan'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primaryNavy,
                minimumSize: const Size.fromHeight(50),
                side: const BorderSide(color: AppColors.primaryNavy),
                shape: const StadiumBorder(),
              ),
            );
          },
        ),
        TextButton(
          onPressed: () => context.go('/activity'),
          child: const Text('Ke beranda'),
        ),
      ],
    );
  }
}
