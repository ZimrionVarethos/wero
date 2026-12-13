import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/providers/magma_providers.dart';
import '../../../models/disaster_event.dart';
import '../../../models/bmkg_quake.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';
import '../../../widgets/icons/solar_icon.dart';
import '../../../widgets/magma_status.dart';
import '../../../widgets/wero_dialog.dart';
import 'highlight_card.dart';

class MagmaHighlightCard extends ConsumerWidget {
  const MagmaHighlightCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedVolcanoProvider).asData?.value;
    final catalog = ref.watch(magmaVolcanoesProvider);
    final data = catalog.asData?.value;
    final volcanoes =
        data?.items
            .where((item) => item['code'] is String && item['name'] is String)
            .toList() ??
        [];
    final volcano =
        volcanoes.where((item) => item['code'] == selected).firstOrNull ??
        volcanoes.firstOrNull;
    final code = volcano?['code'] as String?;
    final stale =
        data != null &&
        (data.stale || data.offline || DateTime.now().isAfter(data.expiresAt));
    final label = volcano?['activityLabel'];
    return HighlightCard(
      source: 'MAGMA Indonesia · PVMBG',
      title: volcano?['name'] as String? ?? 'Kabar gunung api',
      subtitle: volcano?['province'] as String?,
      symbol: SolarSymbol.mountain,
      tint: AppColors.peach,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (catalog.isLoading && data == null)
            const LinearProgressIndicator()
          else if (catalog.hasError && data == null)
            Text(
              'Data MAGMA belum dapat dimuat.',
              style: AppTextStyles.bodySecondary,
            )
          else if (volcano == null)
            Text(
              'Belum ada laporan gunung yang tersedia.',
              style: AppTextStyles.bodySecondary,
            )
          else
            HighlightFacts(
              facts: [
                (
                  label: 'Status dari MAGMA',
                  value: label is String && label.isNotEmpty
                      ? label
                      : 'Belum tersedia',
                ),
                (
                  label: 'Berlaku sejak',
                  value: highlightDate(volcano['statusSince']),
                ),
              ],
            ),
          if (data != null) ...[
            const SizedBox(height: 12),
            Text(
              '${data.offline ? 'Offline · ' : ''}${stale ? 'Salinan tersimpan · ' : 'Sinkron · '}${highlightTime(data.fetchedAt)}',
              style: AppTextStyles.caption.copyWith(fontSize: 11),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            magmaDisclaimer,
            style: AppTextStyles.caption.copyWith(fontSize: 11),
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 4,
            runSpacing: 4,
            children: [
              TextButton.icon(
                onPressed: catalog.isLoading && data == null
                    ? null
                    : catalog.hasError && data == null
                    ? () => ref.invalidate(magmaVolcanoesProvider)
                    : () => context.push(
                        code == null ? '/magma' : '/magma/$code',
                      ),
                iconAlignment: IconAlignment.end,
                icon: const SolarIcon(SolarSymbol.arrow, size: 18),
                label: Text(
                  catalog.hasError && data == null
                      ? 'Coba lagi'
                      : code == null
                      ? 'Buka katalog'
                      : 'Lihat laporan',
                ),
              ),
              if (code != null)
                TextButton(
                  onPressed: () => context.push('/magma'),
                  child: const Text('Ganti gunung'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class QuakeHighlightCard extends StatelessWidget {
  const QuakeHighlightCard({
    super.key,
    required this.quake,
    required this.onRetry,
  });
  final AsyncValue<BmkgQuake>? quake;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final quake = this.quake;
    final data = quake?.asData?.value;
    return HighlightCard(
      source: 'BMKG · Gempa bumi',
      title: 'Gempa terbaru',
      subtitle: data?.wilayah,
      symbol: SolarSymbol.pulse,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (quake == null)
            Text('Geser untuk memuat data BMKG.', style: AppTextStyles.caption)
          else if (quake.isLoading && data == null)
            const LinearProgressIndicator()
          else if (data == null)
            Text(
              'Data gempa belum dapat dimuat.',
              style: AppTextStyles.bodySecondary,
            )
          else ...[
            HighlightFacts(
              facts: [
                (label: 'Magnitudo', value: data.formattedMagnitude),
                (label: 'Kedalaman', value: data.kedalaman),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Keterangan BMKG',
              style: AppTextStyles.badge.copyWith(fontSize: 11),
            ),
            const SizedBox(height: 5),
            Text(data.potensi, style: AppTextStyles.caption),
            const SizedBox(height: 12),
            Text(
              '${data.isStale ? 'Salinan tersimpan · ' : ''}Kejadian · ${highlightTime(data.dateTime)}',
              style: AppTextStyles.caption.copyWith(fontSize: 11),
            ),
          ],
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: quake == null || (quake.isLoading && data == null)
                ? null
                : data == null
                ? onRetry
                : () => showDialog<void>(
                    context: context,
                    builder: (dialogContext) => WeroDialog(
                      title: 'Data gempa · BMKG',
                      icon: Icons.show_chart_rounded,
                      body: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(data.wilayah, style: AppTextStyles.cardTitle),
                          const SizedBox(height: 12),
                          Text('Kejadian: ${highlightTime(data.dateTime)}'),
                          const SizedBox(height: 8),
                          Text('Magnitudo: ${data.formattedMagnitude}'),
                          Text('Kedalaman: ${data.kedalaman}'),
                          Text('Koordinat: ${data.coordinates}'),
                          if (data.dirasakan?.isNotEmpty == true)
                            Text('Dirasakan: ${data.dirasakan}'),
                          const SizedBox(height: 12),
                          Text(data.potensi),
                          if (data.isStale) ...[
                            const SizedBox(height: 8),
                            const Text(
                              'Salinan tersimpan; pembaruan belum terkonfirmasi.',
                            ),
                          ],
                        ],
                      ),
                      actions: [
                        OutlinedButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          child: const Text('Tutup'),
                        ),
                        FilledButton(
                          onPressed: () => _openSource(
                            dialogContext,
                            Uri.https('www.bmkg.go.id', '/gempabumi'),
                          ),
                          child: const Text('Buka BMKG'),
                        ),
                      ],
                    ),
                  ),
            iconAlignment: IconAlignment.end,
            icon: const SolarIcon(SolarSymbol.arrow, size: 18),
            label: Text(
              data == null && quake?.hasError == true
                  ? 'Coba lagi'
                  : 'Detail gempa',
            ),
          ),
        ],
      ),
    );
  }
}

List<DisasterEvent> officialHighlightBulletins(List<DisasterEvent> events) {
  const sources = {
    'MAGMA',
    'PVMBG',
    'MAGMA INDONESIA',
    'MAGMA INDONESIA, PVMBG',
  };
  const hosts = {'magma.esdm.go.id', 'vsi.esdm.go.id', 'geologi.esdm.go.id'};
  final seen = <String>{};
  return events
      .where((event) {
        final uri = Uri.tryParse(event.sourceUrl ?? '');
        return sources.contains(event.source.trim().toUpperCase()) &&
            event.headline.trim().isNotEmpty &&
            uri?.scheme == 'https' &&
            uri!.userInfo.isEmpty &&
            (!uri.hasPort || uri.port == 443) &&
            hosts.contains(uri.host) &&
            seen.add(
              '${event.source}:${event.sourceEventId.isEmpty ? event.id : event.sourceEventId}',
            );
      })
      .take(3)
      .toList();
}

class BulletinHighlightCard extends StatelessWidget {
  const BulletinHighlightCard({super.key, required this.event});
  final DisasterEvent event;

  @override
  Widget build(BuildContext context) => HighlightCard(
    source: event.source,
    title: event.headline,
    subtitle: event.disasterType,
    symbol: event.disasterType.toLowerCase().contains('tsunami')
        ? SolarSymbol.waves
        : SolarSymbol.mountain,
    body: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (event.occurredAt != null)
          Text(
            'Waktu kejadian · ${highlightTime(event.occurredAt!)}',
            style: AppTextStyles.caption,
          ),
        if (event.message?.isNotEmpty == true) ...[
          const SizedBox(height: 10),
          Text(
            event.message!,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodySecondary,
          ),
        ],
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: () => _openSource(context, Uri.parse(event.sourceUrl!)),
          iconAlignment: IconAlignment.end,
          icon: const SolarIcon(SolarSymbol.arrow, size: 18),
          label: const Text('Buka laporan sumber'),
        ),
      ],
    ),
  );
}

Future<void> _openSource(BuildContext context, Uri uri) async {
  var opened = false;
  try {
    opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {}
  if (!opened && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Laporan sumber belum dapat dibuka.')),
    );
  }
}
