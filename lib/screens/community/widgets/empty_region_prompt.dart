import 'package:flutter/material.dart';
import 'package:wero/theme/wero_icons.dart';

import '../../../theme/app_spacing.dart';
import '../../../theme/app_text_styles.dart';
import '../../../widgets/atlas_primary_button.dart';
import '../../../widgets/atlas_scaffold.dart';
import '../../../widgets/cards/app_card.dart';

class EmptyRegionPrompt extends StatelessWidget {
  const EmptyRegionPrompt({super.key, required this.onConfigureRegion});

  final VoidCallback onConfigureRegion;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        child: AppCard(
          featured: true,
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const WeroIconDisc(
                icon: WeroIcons.location_on_outlined,
                peach: true,
                size: 52,
                iconSize: 24,
              ),
              const SizedBox(height: AppSpacing.base),
              Text(
                'Wilayah Profil Belum Diatur',
                style: AppTextStyles.screenTitle,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Pilih kabupaten atau kota di menu Profil untuk membaca kabar warga di sekitarmu.',
                style: AppTextStyles.bodySecondary,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.lg),
              AtlasPrimaryButton(
                label: 'Atur Wilayah Sekarang',
                onPressed: onConfigureRegion,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
