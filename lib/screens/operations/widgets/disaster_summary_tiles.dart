import 'package:flutter/material.dart';
import 'package:wero/theme/wero_icons.dart';

import '../../../models/bmkg_quake.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_text_styles.dart';
import '../../../widgets/cards/app_card.dart';

class DisasterSummaryTiles extends StatelessWidget {
  const DisasterSummaryTiles({super.key, required this.quake});

  final BmkgQuake quake;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildMetricTile(
            label: 'Indikator',
            value: quake.severity,
            icon: WeroIcons.shield_outlined,
            color: quake.severityColor,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _buildMetricTile(
            label: 'Magnitudo',
            value: quake.formattedMagnitude,
            icon: WeroIcons.waves_rounded,
            color: AppColors.orange,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _buildMetricTile(
            label: 'Tsunami',
            value: quake.isTsunamiPotential ? 'AWAS' : 'NIHIL',
            icon: WeroIcons.tsunami_rounded,
            color: quake.isTsunamiPotential ? AppColors.awas : AppColors.aman,
          ),
        ),
      ],
    );
  }

  Widget _buildMetricTile({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: color),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.caption.copyWith(fontSize: 11.5),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTextStyles.screenTitle.copyWith(fontSize: 15),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
