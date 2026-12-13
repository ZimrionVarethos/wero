import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:wero/theme/wero_icons.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/atlas_primary_button.dart';

class MapZoomControls extends StatelessWidget {
  const MapZoomControls({
    super.key,
    required this.mapController,
    required this.targetLocation,
  });

  final MapController mapController;
  final LatLng targetLocation;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: AppSpacing.lg,
      right: AppSpacing.base,
      child: Column(
        children: [
          WeroHighlightIconButton(
            label: 'Pusatkan ke titik saya',
            size: 46,
            onPressed: () => mapController.move(targetLocation, 15.0),
          ),
          const SizedBox(height: AppSpacing.sm),
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.navy, width: 1.5),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.navy,
                  offset: Offset(0, 2.5),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Column(
              children: [
                IconButton(
                  tooltip: 'Perbesar peta',
                  constraints: const BoxConstraints(
                    minWidth: 44,
                    minHeight: 44,
                  ),
                  icon: const Icon(
                    WeroIcons.add_rounded,
                    color: AppColors.navy,
                    size: 20,
                  ),
                  onPressed: () {
                    final zoom = mapController.camera.zoom;
                    mapController.move(mapController.camera.center, zoom + 1);
                  },
                ),
                Container(width: 24, height: 1, color: AppColors.line),
                IconButton(
                  tooltip: 'Perkecil peta',
                  constraints: const BoxConstraints(
                    minWidth: 44,
                    minHeight: 44,
                  ),
                  icon: const Icon(
                    WeroIcons.remove_rounded,
                    color: AppColors.navy,
                    size: 20,
                  ),
                  onPressed: () {
                    final zoom = mapController.camera.zoom;
                    mapController.move(mapController.camera.center, zoom - 1);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
