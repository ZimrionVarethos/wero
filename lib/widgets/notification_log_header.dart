import 'package:flutter/material.dart';
import 'package:wero/theme/wero_icons.dart';

import '../models/disaster_event.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'atlas_scaffold.dart';

class NotificationLogHeader extends StatelessWidget {
  const NotificationLogHeader({
    super.key,
    required this.visibleEvents,
    required this.onClearAll,
  });
  final List<DisasterEvent> visibleEvents;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 12, 12, 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const WeroIconDisc(icon: WeroIcons.notifications_outlined),
            const SizedBox(width: 12),
            Expanded(
              child: Text('Notifikasi', style: AppTextStyles.sectionTitle),
            ),
            IconButton(
              tooltip: 'Tutup notifikasi',
              onPressed: () => Navigator.pop(context),
              icon: const Icon(WeroIcons.close_rounded),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 6,
          children: [
            Text(
              'Siaran petugas dan informasi BMKG',
              style: AppTextStyles.caption,
            ),
            if (visibleEvents.isNotEmpty)
              TextButton.icon(
                onPressed: onClearAll,
                icon: const Icon(WeroIcons.delete_outline_rounded, size: 17),
                label: const Text('Bersihkan daftar'),
              ),
          ],
        ),
      ],
    ),
  );
}

class NotificationFcmBanner extends StatelessWidget {
  const NotificationFcmBanner({super.key});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(20, 12, 20, 4),
    padding: const EdgeInsets.all(12),
    decoration: AtlasSurfaces.card(radius: 16),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(WeroIcons.touch_app_outlined, size: 18, color: AppColors.orange),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            'Ketuk kartu untuk membuka detail. Geser ke kiri untuk menghapus dari perangkat ini.',
            style: AppTextStyles.caption,
          ),
        ),
      ],
    ),
  );
}
