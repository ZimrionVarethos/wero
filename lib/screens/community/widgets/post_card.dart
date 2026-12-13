import 'package:flutter/material.dart';
import 'package:wero/theme/wero_icons.dart';

import '../../../models/community_post.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_text_styles.dart';
import '../../../widgets/atlas_scaffold.dart';
import 'post_thumbnail.dart';

class PostCard extends StatelessWidget {
  const PostCard({super.key, required this.post, required this.onTap});

  final CommunityPost post;
  final VoidCallback onTap;

  String _formatDate(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m lalu';
    }
    if (diff.inHours < 24) {
      return '${diff.inHours}j lalu';
    }
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  String get _displayTitle {
    if (post.title != null && post.title!.trim().isNotEmpty) {
      return post.title!.trim();
    }
    if (post.body.trim().isNotEmpty) {
      final firstLine = post.body
          .trim()
          .split('\n')
          .firstWhere(
            (line) => line.trim().isNotEmpty,
            orElse: () => post.body.trim(),
          );
      return firstLine.trim();
    }
    return 'Laporan Komunitas';
  }

  @override
  Widget build(BuildContext context) {
    final firstImage = post.images.isNotEmpty ? post.images.first : null;

    return Container(
      decoration: AtlasSurfaces.card(interactive: true),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              PostThumbnail(
                imageUrl: firstImage?.signedUrl,
                hasHazard: post.hazardTags.isNotEmpty,
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.base),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            _displayTitle,
                            style: AppTextStyles.cardTitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        const Icon(
                          WeroIcons.chevron_right_rounded,
                          size: 20,
                          color: AppColors.navy,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.line,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _buildMetadataRow(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetadataRow() {
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              if (post.categoryName != null) ...[
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.peach,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.navy),
                    ),
                    child: Text(
                      post.categoryName!,
                      style: AppTextStyles.badge.copyWith(fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              Flexible(
                child: Text(
                  _formatDate(post.createdAt),
                  style: AppTextStyles.caption.copyWith(fontSize: 12),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        if (post.isCached)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.canvas,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.line),
            ),
            child: Text(
              'Tersimpan',
              style: AppTextStyles.caption.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          )
        else
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 128),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  WeroIcons.location_on_outlined,
                  size: 14,
                  color: AppColors.muted,
                ),
                const SizedBox(width: 2),
                Flexible(
                  child: Text(
                    post.regionName ?? 'Indonesia',
                    style: AppTextStyles.caption.copyWith(fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
