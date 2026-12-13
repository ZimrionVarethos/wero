import 'package:flutter/material.dart';
import 'package:wero/theme/wero_icons.dart';

import '../../../models/family_checkin.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../utils/family_sharing.dart';
import '../../../widgets/cards/app_card.dart';

class FamilyCheckinCard extends StatelessWidget {
  const FamilyCheckinCard({super.key, required this.checkin, this.onShare});
  final FamilyCheckin checkin;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    final color = switch (checkin.status) {
      'SAFE' => AppColors.aman,
      'EVACUATING' => AppColors.siaga,
      'NEED_HELP' => AppColors.awas,
      _ => AppColors.navy,
    };
    final icon = switch (checkin.status) {
      'SAFE' => WeroIcons.check_circle_outline,
      'EVACUATING' => WeroIcons.directions_walk,
      'NEED_HELP' => WeroIcons.help_outline,
      _ => WeroIcons.info_outline,
    };
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Icon(icon, color: color),
              Text(
                checkin.statusLabel,
                style: AppTextStyles.cardTitle.copyWith(color: color),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Dicatat: ${formatFamilyTime(checkin.createdAt)}',
            style: AppTextStyles.caption,
          ),
          if (checkin.note?.trim().isNotEmpty ?? false)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(checkin.note!, style: AppTextStyles.body),
            ),
          if (hasFamilyCoordinates(checkin))
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                'Lokasi saat check-in tersimpan pribadi.',
                style: AppTextStyles.caption,
              ),
            ),
          const SizedBox(height: 12),
          Text(
            'Tersimpan di akun Anda. Penerimaan pesan oleh kerabat tidak dilacak Wero.',
            style: AppTextStyles.caption,
          ),
          if (onShare != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: OutlinedButton.icon(
                onPressed: onShare,
                icon: const Icon(WeroIcons.visibility_outlined, size: 18),
                label: const Text('Pratinjau & bagikan'),
              ),
            ),
        ],
      ),
    );
  }
}
