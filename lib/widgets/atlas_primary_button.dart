import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Primary action used across Atlas onboarding screens.
class AtlasPrimaryButton extends StatelessWidget {
  const AtlasPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      iconAlignment: IconAlignment.end,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.accentOrange,
        foregroundColor: AppColors.primaryText,
        minimumSize: const Size(128, 52),
        shape: const StadiumBorder(),
      ),
      onPressed: onPressed,
      icon: const Icon(Icons.arrow_forward_rounded),
      label: Text(label),
    );
  }
}
