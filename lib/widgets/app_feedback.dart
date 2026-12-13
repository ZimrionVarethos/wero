import 'package:flutter/material.dart';
import 'package:wero/theme/wero_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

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
    final illustrationSize = compact ? 52.0 : 64.0;
    final borderColor = switch (kind) {
      AppFeedbackKind.error => AppColors.orange.withValues(alpha: 0.45),
      AppFeedbackKind.offline => AppColors.navy.withValues(alpha: 0.35),
      _ => AppColors.line,
    };

    return Semantics(
      liveRegion: kind == AppFeedbackKind.loading,
      child: Container(
        padding: EdgeInsets.all(compact ? AppSpacing.md : AppSpacing.base),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: borderColor),
          borderRadius: BorderRadius.circular(AppRadius.card),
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
                        color: AppColors.orange,
                        backgroundColor: AppColors.canvas,
                      ),
                    ),
                  ],
                  if (onRetry != null || onSecondaryAction != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        if (onRetry != null)
                          OutlinedButton.icon(
                            onPressed: onRetry,
                            icon: const Icon(WeroIcons.refresh_rounded, size: 17),
                            label: Text(retryLabel),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(88, 44),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                            ),
                          ),
                        if (onSecondaryAction != null &&
                            secondaryActionLabel != null)
                          TextButton(
                            onPressed: onSecondaryAction,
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
      AppFeedbackKind.loading ||
      AppFeedbackKind.empty => 'assets/images/atlas/tera-sapa.webp',
      AppFeedbackKind.error => 'assets/images/atlas/tera.webp',
      AppFeedbackKind.offline => 'assets/images/atlas/tera-pandu.webp',
    };

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.peach.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Image.asset(
        asset,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
      ),
    );
  }
}
