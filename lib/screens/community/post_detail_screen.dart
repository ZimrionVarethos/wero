import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wero/theme/wero_icons.dart';

import '../../core/providers/community_providers.dart';
import '../../core/providers/supabase_providers.dart';
import '../../models/community_post.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/app_header.dart';
import '../../widgets/atlas_scaffold.dart';
import '../../widgets/cards/app_card.dart';
import 'widgets/report_post_dialog.dart';

class PostDetailScreen extends ConsumerStatefulWidget {
  const PostDetailScreen({super.key, required this.post});

  final CommunityPost post;

  @override
  ConsumerState<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends ConsumerState<PostDetailScreen> {
  bool _isDeleting = false;

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Postingan?'),
        content: const Text(
          'Postingan yang dihapus tidak akan ditampilkan lagi di feed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.awas),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isDeleting = true);
    try {
      final success = await ref
          .read(communityServiceProvider)
          .softDeletePost(widget.post.id);
      if (success && mounted) {
        ref.read(communityFeedProvider.notifier).removePost(widget.post.id);
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Postingan berhasil dihapus.')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isDeleting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal: $e'),
            backgroundColor: AppColors.awas,
          ),
        );
      }
    }
  }

  void _openReportDialog() {
    showDialog(
      context: context,
      builder: (_) => ReportPostDialog(postId: widget.post.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final isAuthor = currentUser?.id == widget.post.authorId;

    return AtlasScaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppHeader(
        title: 'Detail Kabar Warga',
        actions: [
          if (isAuthor)
            IconButton(
              icon: _isDeleting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(WeroIcons.delete_outline, color: AppColors.awas),
              tooltip: 'Hapus Postingan',
              onPressed: _isDeleting ? null : _confirmDelete,
            )
          else
            IconButton(
              icon: const Icon(WeroIcons.flag_outlined, color: AppColors.navy),
              tooltip: 'Laporkan Konten',
              onPressed: _openReportDialog,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.post.isPendingReview)
              Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.peach,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  border: Border.all(color: AppColors.navy),
                ),
                child: Row(
                  children: [
                    const Icon(
                      WeroIcons.shield_outlined,
                      color: AppColors.orange,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Postingan ini sedang dalam peninjauan moderasi komunitas.',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.navy,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            AppCard(
              featured: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildAuthorHeader(),
                  const SizedBox(height: AppSpacing.base),
                  if (widget.post.title != null &&
                      widget.post.title!.isNotEmpty) ...[
                    Text(widget.post.title!, style: AppTextStyles.display),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  _buildTags(),
                  const SizedBox(height: AppSpacing.base),
                  Text(
                    widget.post.body,
                    style: AppTextStyles.body.copyWith(height: 1.6),
                  ),
                ],
              ),
            ),
            if (widget.post.images.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.base),
              _buildImagesGallery(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAuthorHeader() {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.peach,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.navy, width: 1.2),
          ),
          child: Text(
            widget.post.authorName.isNotEmpty
                ? widget.post.authorName[0].toUpperCase()
                : 'W',
            style: AppTextStyles.screenTitle.copyWith(color: AppColors.orange),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.post.authorName,
                style: AppTextStyles.label.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${widget.post.createdAt.day}/${widget.post.createdAt.month}/${widget.post.createdAt.year} · ${widget.post.regionName ?? "Indonesia"}',
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTags() {
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        if (widget.post.categoryName != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.peach,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.navy),
            ),
            child: Text(widget.post.categoryName!, style: AppTextStyles.badge),
          ),
        ...widget.post.hazardTags.map(
          (t) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.canvas,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.line),
            ),
            child: Text('#${t.name}', style: AppTextStyles.caption),
          ),
        ),
      ],
    );
  }

  Widget _buildImagesGallery() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widget.post.images.map((img) {
        if (img.signedUrl == null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Container(
            decoration: AtlasSurfaces.card(),
            clipBehavior: Clip.antiAlias,
            child: Image.network(
              img.signedUrl!,
              fit: BoxFit.cover,
              width: double.infinity,
              errorBuilder: (_, _, _) => Container(
                height: 180,
                color: AppColors.canvas,
                child: const Center(
                  child: Icon(
                    WeroIcons.broken_image_outlined,
                    color: AppColors.muted,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
