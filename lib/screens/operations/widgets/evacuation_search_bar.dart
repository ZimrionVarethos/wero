import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/atlas_scaffold.dart';

class EvacuationSearchBar extends StatelessWidget {
  const EvacuationSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.canvas,
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        AppSpacing.sm,
        AppSpacing.pagePadding,
        AppSpacing.sm,
      ),
      child: WeroSearchField(
        controller: controller,
        hintText: 'Cari nama posko, titik kumpul, atau jalan…',
        onChanged: onChanged,
        onSubmitted: onChanged,
        onClear: onClear,
        showClear: controller.text.isNotEmpty,
      ),
    );
  }
}
