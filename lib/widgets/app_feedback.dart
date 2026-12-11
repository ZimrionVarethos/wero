import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Shared visual treatment for loading, empty, offline, and failed data states.
enum AppFeedbackKind { loading, empty, error, offline }

class AppFeedbackCard extends StatelessWidget {
  const AppFeedbackCard({
    super.key,
    required this.kind,
    required this.title,
    required this.message,
    this.onRetry,
    this.retryLabel = 'Coba lagi',
    this.onSecondaryAction,
    this.secondaryActionLabel,
    this.compact = false,
  });

  final AppFeedbackKind kind;
  final String title;
  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;
  final VoidCallback? onSecondaryAction;
  final String? secondaryActionLabel;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final illustrationSize = compact ? 54.0 : 68.0;
    final background = switch (kind) {
      AppFeedbackKind.loading || AppFeedbackKind.offline =>
        const Color(0xFFDCE5EF),
      AppFeedbackKind.empty => AppColors.surfaceWhite,
      AppFeedbackKind.error => const Color(0xFFFFF7F1),
    };

    return Semantics(
      liveRegion: kind == AppFeedbackKind.loading,
      child: Container(
        padding: EdgeInsets.all(compact ? AppSpacing.md : AppSpacing.base),
        decoration: BoxDecoration(
          color: background,
          border: Border.all(
            color: kind == AppFeedbackKind.error
                ? AppColors.borderNeutral
                : AppColors.primaryNavy.withValues(alpha: 0.24),
          ),
          borderRadius: BorderRadius.circular(compact ? 18 : 22),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1412263F),
              blurRadius: 14,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _TeraStateMark(size: illustrationSize, kind: kind),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.cardTitle),
                  const SizedBox(height: AppSpacing.xs),
                  Text(message, style: AppTextStyles.bodySecondary),
                  if (kind == AppFeedbackKind.loading) ...[
                    const SizedBox(height: AppSpacing.md),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: const LinearProgressIndicator(
                        minHeight: 4,
                        color: AppColors.accentOrange,
                        backgroundColor: AppColors.surfaceWhite,
                      ),
                    ),
                  ],
                  if (onRetry != null || onSecondaryAction != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        if (onRetry != null)
                          TextButton.icon(
                            onPressed: onRetry,
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            label: Text(retryLabel),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.primaryNavy,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                              ),
                            ),
                          ),
                        if (onSecondaryAction != null &&
                            secondaryActionLabel != null)
                          TextButton(
                            onPressed: onSecondaryAction,
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.mutedText,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                              ),
                            ),
                            child: Text(secondaryActionLabel!),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TeraStateMark extends StatelessWidget {
  const _TeraStateMark({required this.size, required this.kind});

  final double size;
  final AppFeedbackKind kind;

  @override
  Widget build(BuildContext context) {
    final asset = switch (kind) {
      AppFeedbackKind.loading || AppFeedbackKind.empty =>
        'assets/images/atlas/tera-sapa.webp',
      AppFeedbackKind.error => 'assets/images/atlas/tera.webp',
      AppFeedbackKind.offline => 'assets/images/atlas/tera-pandu.webp',
    };

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withValues(alpha: 0.76),
        borderRadius: BorderRadius.circular(size * 0.35),
        border: Border.all(color: AppColors.surfaceWhite),
      ),
      child: Image.asset(
        asset,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
      ),
    );
  }
}
