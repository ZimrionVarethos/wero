import 'package:flutter/material.dart';
import 'package:wero/theme/wero_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'atlas_scaffold.dart';

class AtlasSectionHero extends StatelessWidget {
  const AtlasSectionHero({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.description,
    this.icon = WeroIcons.landscape_outlined,
    this.imageAsset,
    this.imageAlignment = Alignment.topCenter,
    this.trailing,
  });

  final String eyebrow;
  final String title;
  final String description;
  final IconData icon;
  final String? imageAsset;
  final Alignment imageAlignment;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Container(
    decoration: AtlasSurfaces.card(featured: true),
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (imageAsset != null)
          Image.asset(
            imageAsset!,
            height: 140,
            width: double.infinity,
            fit: BoxFit.cover,
            alignment: imageAlignment,
            excludeFromSemantics: true,
          ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.base),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.peach,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.navy, width: 1),
                    ),
                    child: Icon(icon, size: 17, color: AppColors.orange),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      eyebrow.toUpperCase(),
                      style: AppTextStyles.badge.copyWith(
                        color: AppColors.navy,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(title, style: AppTextStyles.display),
              const SizedBox(height: 8),
              Text(description, style: AppTextStyles.bodySecondary),
              if (trailing != null) ...[const SizedBox(height: 14), trailing!],
            ],
          ),
        ),
      ],
    ),
  );
}
