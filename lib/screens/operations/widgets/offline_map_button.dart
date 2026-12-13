import 'package:flutter/material.dart';
import 'package:wero/theme/wero_icons.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';

class OfflineMapButton extends StatelessWidget {
  const OfflineMapButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: AppColors.navy, width: 1.5),
            boxShadow: const [
              BoxShadow(
                color: AppColors.navy,
                offset: Offset(0, 2),
                blurRadius: 0,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                WeroIcons.download_for_offline_outlined,
                size: 16,
                color: AppColors.orange,
              ),
              const SizedBox(width: 6),
              Text(
                'Simpan Posko',
                style: AppTextStyles.label.copyWith(fontSize: 12.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
