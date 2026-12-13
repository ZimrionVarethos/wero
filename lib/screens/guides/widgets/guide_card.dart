import 'package:flutter/material.dart';
import 'package:wero/theme/wero_icons.dart';

import '../../../models/emergency_guide.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_text_styles.dart';
import '../../../widgets/atlas_scaffold.dart';
import '../../../widgets/cards/app_card.dart';

class GuideCard extends StatelessWidget {
  const GuideCard({super.key, required this.guide, required this.onTap});

  final EmergencyGuide guide;
  final VoidCallback onTap;

  IconData get _categoryIcon {
    return switch (guide.category) {
      GuideCategory.earthquake => WeroIcons.landscape_outlined,
      GuideCategory.flood => WeroIcons.water_outlined,
      GuideCategory.fire => WeroIcons.local_fire_department_outlined,
      GuideCategory.tsunami => WeroIcons.waves_outlined,
      GuideCategory.landslide => WeroIcons.terrain_outlined,
      GuideCategory.firstAid => WeroIcons.medical_services_outlined,
      GuideCategory.volcano => WeroIcons.volcano_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WeroIconDisc(icon: _categoryIcon, peach: true),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.canvas,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Text(
                    guide.categoryLabel,
                    style: AppTextStyles.badge.copyWith(fontSize: 11),
                  ),
                ),
                const SizedBox(height: 6),
                Text(guide.title, style: AppTextStyles.cardTitle),
                const SizedBox(height: 4),
                Text(
                  guide.summary,
                  style: AppTextStyles.caption,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          const Padding(
            padding: EdgeInsets.only(top: 10),
            child: Icon(
              WeroIcons.chevron_right_rounded,
              color: AppColors.navy,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }
}
