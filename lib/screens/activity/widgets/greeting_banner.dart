import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_text_styles.dart';
import '../../../widgets/atlas_scaffold.dart';

class GreetingBanner extends StatelessWidget {
  const GreetingBanner({
    super.key,
    this.displayName,
    this.regionName,
    required this.onRegionPressed,
  });

  final String? displayName;
  final String? regionName;
  final VoidCallback onRegionPressed;

  @override
  Widget build(BuildContext context) {
    final name = displayName?.trim().split(RegExp(r'\s+')).firstOrNull;
    final greeting = name == null || name.isEmpty
        ? 'Halo, warga siaga.'
        : 'Halo, $name.';
    return Container(
      width: double.infinity,
      decoration: AtlasSurfaces.card(featured: true),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.card - 1),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/images/atlas/landscape-banner.webp',
                fit: BoxFit.cover,
                alignment: const Alignment(.25, .2),
                excludeFromSemantics: true,
              ),
            ),
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Color(0xE6071B2B),
                      Color(0xA6071B2B),
                      Color(0x66071B2B),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'BERANDA · WE ARE HERO',
                    style: AppTextStyles.badge.copyWith(
                      color: AppColors.peach,
                      letterSpacing: .8,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Semantics(
                    header: true,
                    child: Text(
                      greeting,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.heroTitle.copyWith(
                        fontSize: 28,
                        height: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Siapkan langkah, jaga sesama.',
                    style: AppTextStyles.heroBody.copyWith(
                      fontSize: 14,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 18),
                  OutlinedButton.icon(
                    onPressed: onRegionPressed,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(44, 44),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      backgroundColor: AppColors.navyDeep.withValues(alpha: .7),
                      foregroundColor: AppColors.onHero,
                      side: const BorderSide(color: Color(0x99FFFFFF)),
                    ),
                    icon: const Icon(
                      Icons.place_outlined,
                      size: 17,
                      color: AppColors.peach,
                    ),
                    label: Text(
                      regionName ?? 'Atur wilayahmu',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.onHero,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
