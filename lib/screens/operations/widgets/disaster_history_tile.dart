import 'package:flutter/material.dart';
import 'package:wero/theme/wero_icons.dart';

import '../../../models/bmkg_quake.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_text_styles.dart';
import '../../../widgets/cards/app_card.dart';

class DisasterHistoryTile extends StatelessWidget {
  const DisasterHistoryTile({
    super.key,
    required this.quake,
    required this.onTap,
  });

  final BmkgQuake quake;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AppCard(
        onTap: onTap,
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.peach,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.navy, width: 1.2),
              ),
              child: Text(
                quake.formattedMagnitude,
                style: AppTextStyles.badge.copyWith(
                  color: AppColors.orange,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    quake.wilayah,
                    style: AppTextStyles.cardTitle.copyWith(fontSize: 15.5),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${quake.tanggal} · ${quake.jam} · ${quake.kedalaman}',
                    style: AppTextStyles.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(
              WeroIcons.chevron_right_rounded,
              size: 21,
              color: AppColors.navy,
            ),
          ],
        ),
      ),
    );
  }
}
