import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wero/theme/wero_icons.dart';

import '../../../models/community_post.dart';
import '../../../routing/app_router.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_text_styles.dart';
import '../../../widgets/app_feedback.dart';
import '../../../widgets/atlas_primary_button.dart';
import '../../../widgets/cards/app_card.dart';
import '../../community/widgets/post_card.dart';

class LocalCommunitySection extends StatelessWidget {
  const LocalCommunitySection({
    super.key,
    required this.cityName,
    required this.postsAsync,
    required this.onRetry,
  });

  final String cityName;
  final AsyncValue<List<CommunityPost>> postsAsync;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Kabar Warga · $cityName', style: AppTextStyles.sectionTitle),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Laporan warga ditampilkan terpisah dari status resmi PVMBG.',
          style: AppTextStyles.caption,
        ),
        const SizedBox(height: AppSpacing.md),
        postsAsync.when(
          data: (posts) => _buildPostList(context, posts),
          loading: () => const AppFeedbackCard(
            kind: AppFeedbackKind.loading,
            title: 'Memuat kabar warga',
            message: 'Mencari laporan terbaru di wilayah ini.',
            compact: true,
          ),
          error: (_, _) => AppFeedbackCard(
            kind: AppFeedbackKind.error,
            title: 'Kabar warga belum dapat dimuat',
            message: 'Periksa koneksi lalu coba lagi.',
            onRetry: onRetry,
            compact: true,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          width: double.infinity,
          child: WeroSecondaryButton(
            label: 'Buka ruang komunitas',
            icon: WeroIcons.arrow_forward_rounded,
            onPressed: () => context.go(AppRoutes.community),
          ),
        ),
      ],
    );
  }

  Widget _buildPostList(BuildContext context, List<CommunityPost> posts) {
    final localPosts = posts.take(3).toList();
    if (localPosts.isEmpty) {
      return AppCard(
        child: Column(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.canvas,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.line),
              ),
              child: const Icon(
                WeroIcons.forum_outlined,
                size: 22,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Belum ada laporan warga di wilayah $cityName.',
              style: AppTextStyles.bodySecondary,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Masuk ke ruang komunitas untuk berbagi kabar lingkungan.',
              style: AppTextStyles.caption,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        for (var i = 0; i < localPosts.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.md),
          PostCard(
            post: localPosts[i],
            onTap: () =>
                context.push(AppRoutes.postDetail, extra: localPosts[i]),
          ),
        ],
      ],
    );
  }
}
