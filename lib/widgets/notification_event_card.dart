import 'package:flutter/material.dart';
import 'package:wero/theme/wero_icons.dart';

import '../models/disaster_event.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'atlas_scaffold.dart';
import 'cards/app_card.dart';

String notificationTimeWib(DateTime? value) {
  if (value == null) return 'Waktu belum tersedia';
  final time = value.toUtc().add(const Duration(hours: 7));
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(time.day)}/${two(time.month)}/${time.year} · ${two(time.hour)}:${two(time.minute)} WIB';
}

(Color, String, String) broadcastStatus(String value) => switch (value
    .toUpperCase()) {
  'AWAS' || 'CRITICAL' => (
    AppColors.awas,
    'AWAS',
    'Ancaman sedang terjadi. Ikuti arahan petugas.',
  ),
  'SIAGA' || 'WARNING' => (
    AppColors.siaga,
    'SIAGA',
    'Bersiap dan periksa arahan kesiapsiagaan.',
  ),
  'WASPADA' || 'ADVISORY' => (
    const Color(0xFF8D5300),
    'WASPADA',
    'Pantau perkembangan dan sumber berwenang.',
  ),
  'AMAN' => (AppColors.aman, 'AMAN', 'Tetap perhatikan pembaruan informasi.'),
  _ => (AppColors.info, 'INFO', 'Informasi untuk diketahui dan diperiksa.'),
};

String notificationHazardLabel(String value) => switch (value.toUpperCase()) {
  'VOLCANO' || 'VOLCANIC' => 'Gunung api',
  'EARTHQUAKE' => 'Gempa bumi',
  'TSUNAMI' => 'Tsunami',
  'LANDSLIDE' => 'Gerakan tanah',
  'FLOOD' => 'Banjir',
  'OTHER' => 'Informasi wilayah',
  _ => value,
};

class NotificationEventContent extends StatelessWidget {
  const NotificationEventContent({
    super.key,
    required this.event,
    this.expanded = false,
  });
  final DisasterEvent event;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final (color, status, hint) = broadcastStatus(event.severity);
    final target = event.targetType == 'ALL'
        ? 'Nasional'
        : event.targetRegions.isNotEmpty
        ? event.targetRegions.join(', ')
        : 'Wilayah terpilih';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const WeroIconDisc(
              icon: WeroIcons.notifications_active_outlined,
              size: 42,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SIARAN PETUGAS',
                    style: AppTextStyles.badge.copyWith(
                      color: AppColors.muted,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(event.source, style: AppTextStyles.label),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border.all(color: color),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                status,
                style: AppTextStyles.badge.copyWith(color: color, fontSize: 10),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          event.headline,
          style: expanded
              ? AppTextStyles.sectionTitle
              : AppTextStyles.cardTitle,
        ),
        const SizedBox(height: 8),
        Text(
          notificationTimeWib(event.occurredAt),
          style: AppTextStyles.caption,
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              WeroIcons.location_on_outlined,
              size: 16,
              color: AppColors.orange,
            ),
            const SizedBox(width: 5),
            Expanded(child: Text(target, style: AppTextStyles.caption)),
          ],
        ),
        if (expanded) ...[
          const Divider(height: 30),
          if (event.message?.trim().isNotEmpty == true) ...[
            Text(event.message!, style: AppTextStyles.body),
            const SizedBox(height: 16),
          ],
          Text(hint, style: AppTextStyles.body),
          const SizedBox(height: 14),
          Text(
            'Jenis: ${notificationHazardLabel(event.disasterType)}${event.magnitude == null ? '' : ' · M ${event.magnitude}'}',
            style: AppTextStyles.bodySecondary,
          ),
          const SizedBox(height: 12),
          Text(
            'Siaran ini diteruskan melalui Wero. Level gunung api resmi tetap mengikuti laporan MAGMA Indonesia/PVMBG.',
            style: AppTextStyles.caption,
          ),
        ] else ...[
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Buka detail siaran',
                  style: AppTextStyles.label.copyWith(color: AppColors.orange),
                ),
              ),
              const Icon(
                WeroIcons.arrow_forward_rounded,
                size: 18,
                color: AppColors.navy,
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class NotificationDetailView extends StatelessWidget {
  const NotificationDetailView({
    super.key,
    required this.event,
    required this.onClose,
    required this.onOpenMap,
  });
  final DisasterEvent event;
  final VoidCallback onClose;
  final VoidCallback onOpenMap;

  @override
  Widget build(BuildContext context) => AtlasScaffold(
    appBar: AppBar(
      title: const Text('Detail notifikasi'),
      leading: IconButton(
        tooltip: 'Kembali ke notifikasi',
        onPressed: onClose,
        icon: const Icon(WeroIcons.arrow_back_rounded),
      ),
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                featured: true,
                child: NotificationEventContent(event: event, expanded: true),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onOpenMap,
                icon: const Icon(WeroIcons.map_outlined),
                label: const Text('Buka peta bantuan'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: onClose,
                child: const Text('Kembali ke notifikasi'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
