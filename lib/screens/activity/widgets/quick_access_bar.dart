import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../routing/app_router.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_text_styles.dart';
import '../../../widgets/cards/app_card.dart';
import '../../../widgets/icons/solar_icon.dart';

class QuickAccessBar extends StatelessWidget {
  const QuickAccessBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickBannerCard(
            icon: 'family',
            accentPeach: true,
            title: 'Kerabat Siaga',
            subtitle: 'Kontak darurat',
            onTap: () => context.push(AppRoutes.family),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _QuickBannerCard(
            icon: 'guide',
            accentPeach: false,
            title: 'Panduan Siaga',
            subtitle: 'Langkah warga',
            onTap: () => context.push(AppRoutes.guides),
          ),
        ),
      ],
    );
  }
}

class _QuickBannerCard extends StatelessWidget {
  const _QuickBannerCard({
    required this.icon,
    required this.accentPeach,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String icon;
  final bool accentPeach;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: accentPeach ? AppColors.peach : AppColors.canvas,
              shape: BoxShape.circle,
              border: Border.all(
                color: accentPeach ? AppColors.navy : AppColors.line,
              ),
            ),
            child: SolarIcon(
              icon,
              size: 19,
              color: accentPeach ? AppColors.orange : AppColors.navy,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: AppTextStyles.label.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTextStyles.caption.copyWith(fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
