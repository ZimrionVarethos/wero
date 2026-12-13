import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wero/theme/wero_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'atlas_scaffold.dart';

class VolcanoTourEntry extends StatelessWidget {
  const VolcanoTourEntry({super.key});

  @override
  Widget build(BuildContext context) => Container(
    decoration: AtlasSurfaces.card(interactive: true, featured: true),
    clipBehavior: Clip.antiAlias,
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.push('/volcano-tour'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Image.asset(
                  'assets/images/atlas/merapi-fajar-mobile.jpg',
                  height: 136,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  alignment: const Alignment(0, -0.58),
                  excludeFromSemantics: true,
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.navy, width: 1),
                    ),
                    child: Text(
                      'SIMULASI · OFFLINE',
                      style: AppTextStyles.badge,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.base),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Jelajahi gunung 3D',
                          style: AppTextStyles.screenTitle,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Putar, perbesar, dan kenali bagian serta bahaya gunung rekaan.',
                          style: AppTextStyles.bodySecondary,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.peach,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.navy, width: 1),
                    ),
                    child: const Icon(
                      WeroIcons.chevron_right_rounded,
                      color: AppColors.orange,
                      size: 22,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
