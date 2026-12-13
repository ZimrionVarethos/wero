import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.height = 26.0, this.light = false});

  final double height;
  final bool light;

  @override
  Widget build(BuildContext context) {
    final asset = light
        ? 'assets/images/atlas/wordmark-white.png'
        : 'assets/images/atlas/wordmark.webp';

    return Image.asset(
      asset,
      height: height,
      fit: BoxFit.contain,
      semanticLabel: 'Wero',
      errorBuilder: (context, error, stackTrace) {
        final color = light ? AppColors.onHero : AppColors.navy;
        return Text(
          'Wero',
          style: AppTextStyles.sectionTitle.copyWith(
            fontWeight: FontWeight.w800,
            color: color,
          ),
        );
      },
    );
  }
}
