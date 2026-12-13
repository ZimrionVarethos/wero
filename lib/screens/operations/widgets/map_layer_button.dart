import 'package:flutter/material.dart';
import 'package:wero/theme/wero_icons.dart';

import '../../../models/map_configuration.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../widgets/atlas_scaffold.dart';

export '../../../models/map_configuration.dart' show EvacuationMapStyle;

IconData mapStyleIcon(EvacuationMapStyle style) => switch (style) {
  EvacuationMapStyle.openStreetMap => WeroIcons.public_outlined,
  EvacuationMapStyle.satellite => WeroIcons.satellite_alt_outlined,
  EvacuationMapStyle.streets => WeroIcons.map_outlined,
  EvacuationMapStyle.outdoors => WeroIcons.terrain_outlined,
};

class MapLayerButton extends StatelessWidget {
  const MapLayerButton({
    super.key,
    required this.selectedStyle,
    required this.onStyleChanged,
    required this.mapboxAvailable,
    this.loading = false,
  });
  final EvacuationMapStyle selectedStyle;
  final ValueChanged<EvacuationMapStyle> onStyleChanged;
  final bool mapboxAvailable;
  final bool loading;

  @override
  Widget build(BuildContext context) => PopupMenuButton<EvacuationMapStyle>(
    tooltip: 'Pilih tampilan peta',
    initialValue: selectedStyle,
    onSelected: onStyleChanged,
    offset: const Offset(0, 50),
    color: AppColors.surface,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(22),
      side: const BorderSide(color: AppColors.navy),
    ),
    itemBuilder: (context) => EvacuationMapStyle.values.map((style) {
      final enabled = !style.usesMapbox || mapboxAvailable;
      final selected = style == selectedStyle;
      return PopupMenuItem<EvacuationMapStyle>(
        value: style,
        enabled: enabled,
        child: Row(
          children: [
            Icon(
              mapStyleIcon(style),
              size: 20,
              color: enabled ? AppColors.orange : AppColors.muted,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    style.label,
                    style: AppTextStyles.label.copyWith(
                      color: enabled ? AppColors.navy : AppColors.muted,
                    ),
                  ),
                  if (!enabled)
                    Text('Mapbox belum tersedia', style: AppTextStyles.caption),
                ],
              ),
            ),
            if (selected)
              const Icon(
                WeroIcons.check_circle_rounded,
                size: 18,
                color: AppColors.navy,
              ),
          ],
        ),
      );
    }).toList(),
    child: Container(
      constraints: const BoxConstraints(minHeight: 46),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: AtlasSurfaces.card(interactive: true, radius: 999),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (loading)
            const SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            Icon(
              mapStyleIcon(selectedStyle),
              size: 18,
              color: AppColors.orange,
            ),
          const SizedBox(width: 7),
          Text(switch (selectedStyle) {
            EvacuationMapStyle.openStreetMap => 'OpenStreetMap',
            EvacuationMapStyle.satellite => 'Satelit',
            EvacuationMapStyle.streets => 'Jalan',
            EvacuationMapStyle.outdoors => 'Topografi',
          }, style: AppTextStyles.label.copyWith(fontSize: 12)),
          const Icon(WeroIcons.keyboard_arrow_down_rounded, size: 18),
        ],
      ),
    ),
  );
}
