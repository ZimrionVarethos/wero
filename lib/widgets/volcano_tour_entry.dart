import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'atlas_scaffold.dart';

class VolcanoTourEntry extends StatelessWidget {
  const VolcanoTourEntry({super.key});
  @override
  Widget build(BuildContext context) => Container(
    decoration: AtlasSurfaces.card(color: const Color(0xFFE0E9EF)),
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
                  'assets/images/atlas/merapi.webp',
                  height: 132,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(9),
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
              padding: const EdgeInsets.all(18),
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
                  const SizedBox(width: 10),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: AppColors.primaryNavy,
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
