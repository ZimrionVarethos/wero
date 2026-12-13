import 'package:flutter/material.dart';
import 'package:wero/theme/wero_icons.dart';

import '../../../models/evacuation_point.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_text_styles.dart';
import '../../../widgets/atlas_scaffold.dart';
import '../../../widgets/cards/app_card.dart';

class FacilityCard extends StatelessWidget {
  const FacilityCard({super.key, required this.point, required this.onTap});

  final EvacuationPoint point;
  final VoidCallback onTap;

  IconData get _kindIcon {
    return switch (point.kind) {
      'SHELTER' => WeroIcons.night_shelter_outlined,
      'HEALTH' => WeroIcons.local_hospital_outlined,
      'ASSEMBLY' => WeroIcons.groups_outlined,
      'WATER' => WeroIcons.water_drop_outlined,
      _ => WeroIcons.place_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final isAssemblyOrShelter =
        point.kind == 'ASSEMBLY' || point.kind == 'SHELTER';

    return AppCard(
      onTap: onTap,
      featured: point.kind == 'ASSEMBLY',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WeroIconDisc(
            icon: _kindIcon,
            peach: isAssemblyOrShelter,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: isAssemblyOrShelter
                            ? AppColors.peach
                            : AppColors.canvas,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: isAssemblyOrShelter
                              ? AppColors.navy
                              : AppColors.line,
                        ),
                      ),
                      child: Text(
                        point.kindLabel,
                        style: AppTextStyles.badge.copyWith(fontSize: 11),
                      ),
                    ),
                    if (point.capacity != null)
                      Text(
                        'Kapasitas ${point.capacity} jiwa',
                        style: AppTextStyles.caption,
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(point.name, style: AppTextStyles.cardTitle),
                if (point.description != null &&
                    point.description!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    point.description!,
                    style: AppTextStyles.bodySecondary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (point.address != null && point.address!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        WeroIcons.location_on_outlined,
                        size: 14,
                        color: AppColors.muted,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          point.address!,
                          style: AppTextStyles.caption,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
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
