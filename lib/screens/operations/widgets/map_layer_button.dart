import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_text_styles.dart';

enum EvacuationMapStyle {
  satellite(
    'Satelit 3D (Nyata)',
    'mapbox/satellite-streets-v12',
    Icons.satellite_alt_rounded,
  ),
  streets('Jalanan (Streets)', 'mapbox/streets-v12', Icons.map_outlined),
  outdoors('Topografi', 'mapbox/outdoors-v12', Icons.terrain_outlined);

  const EvacuationMapStyle(this.label, this.styleId, this.icon);

  final String label;
  final String styleId;
  final IconData icon;
}

class MapLayerButton extends StatelessWidget {
  const MapLayerButton({
    super.key,
    required this.selectedStyle,
    required this.onStyleChanged,
  });

  final EvacuationMapStyle selectedStyle;
  final ValueChanged<EvacuationMapStyle> onStyleChanged;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<EvacuationMapStyle>(
      tooltip: 'Pilih Tampilan Peta',
      initialValue: selectedStyle,
      onSelected: onStyleChanged,
      offset: const Offset(0, 46),
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: const BorderSide(color: AppColors.navy, width: 1.5),
      ),
      itemBuilder: (context) => EvacuationMapStyle.values.map((style) {
        final isSelected = style == selectedStyle;
        return PopupMenuItem<EvacuationMapStyle>(
          value: style,
          child: Row(
            children: [
              Icon(
                style.icon,
                size: 19,
                color: isSelected ? AppColors.orange : AppColors.navy,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  style.label,
                  style: AppTextStyles.label.copyWith(
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              if (isSelected)
                const Icon(
                  Icons.check_circle_rounded,
                  size: 17,
                  color: AppColors.navy,
                ),
            ],
          ),
        );
      }).toList(),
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
            Icon(selectedStyle.icon, size: 16, color: AppColors.orange),
            const SizedBox(width: 6),
            Text(
              selectedStyle == EvacuationMapStyle.satellite
                  ? 'Satelit 3D'
                  : 'Peta',
              style: AppTextStyles.label.copyWith(fontSize: 12.5),
            ),
            const SizedBox(width: 2),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 17,
              color: AppColors.navy,
            ),
          ],
        ),
      ),
    );
  }
}
