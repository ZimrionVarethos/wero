import 'package:flutter/material.dart';
import 'package:wero/theme/wero_icons.dart';

import '../../../models/bmkg_quake.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_text_styles.dart';
import '../../../widgets/cards/app_card.dart';
import 'bmkg_alert_detail_sheet.dart';

class ExecutiveAlertCard extends StatelessWidget {
  const ExecutiveAlertCard({super.key, required this.quake});

  final BmkgQuake quake;

  void _openDetail(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => BmkgAlertDetailSheet(quake: quake),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      featured: true,
      onTap: () => _openDetail(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: quake.severityColor,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  quake.formattedMagnitude,
                  style: AppTextStyles.badge.copyWith(color: AppColors.onHero),
                ),
              ),
              const SizedBox(width: AppSpacing.xs + 2),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.peach,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.navy),
                  ),
                  child: Text(
                    'BMKG · ${quake.severity}',
                    style: AppTextStyles.badge.copyWith(fontSize: 11),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const Spacer(),
              Text(quake.jam, style: AppTextStyles.caption),
              const SizedBox(width: 4),
              const Icon(
                WeroIcons.chevron_right_rounded,
                size: 20,
                color: AppColors.navy,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(quake.wilayah, style: AppTextStyles.cardTitle),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                quake.isTsunamiPotential
                    ? WeroIcons.warning_amber_rounded
                    : WeroIcons.check_circle_outline_rounded,
                size: 16,
                color: quake.isTsunamiPotential
                    ? AppColors.awas
                    : AppColors.aman,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  quake.potensi,
                  style: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.w700,
                    color: quake.isTsunamiPotential
                        ? AppColors.awas
                        : AppColors.aman,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'Kedalaman ${quake.kedalaman}',
                style: AppTextStyles.caption,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
