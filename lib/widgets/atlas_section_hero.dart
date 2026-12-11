import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'atlas_scaffold.dart';

class AtlasSectionHero extends StatelessWidget {
  const AtlasSectionHero({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.description,
    this.icon = Icons.landscape_outlined,
    this.imageAsset,
    this.trailing,
  });
  final String eyebrow;
  final String title;
  final String description;
  final IconData icon;
  final String? imageAsset;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Container(
    decoration: AtlasSurfaces.card(color: const Color(0xFFE4ECF3)),
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (imageAsset != null)
          Image.asset(
            imageAsset!,
            height: 135,
            width: double.infinity,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
          ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 18, color: AppColors.accentOrange),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      eyebrow.toUpperCase(),
                      style: AppTextStyles.badge.copyWith(
                        color: AppColors.primaryNavy,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(title, style: AppTextStyles.display.copyWith(fontSize: 26)),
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
