import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_text_styles.dart';
import '../../../widgets/atlas_scaffold.dart';
import '../../../widgets/icons/solar_icon.dart';

class HighlightCard extends StatelessWidget {
  const HighlightCard({
    super.key,
    required this.source,
    required this.title,
    required this.symbol,
    required this.body,
    this.subtitle,
    this.tint = AppColors.canvas,
  });

  final String source;
  final String title;
  final SolarSymbol symbol;
  final Widget body;
  final String? subtitle;
  final Color tint;

  @override
  Widget build(BuildContext context) => Container(
    decoration: AtlasSurfaces.card(featured: true),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.card - 1),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: tint,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          source,
                          style: AppTextStyles.badge.copyWith(fontSize: 11),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.display.copyWith(
                            fontSize: 23,
                            height: 1.15,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            subtitle!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  SolarIcon(symbol, size: 54, color: AppColors.navy),
                ],
              ),
            ),
          ),
          Padding(padding: const EdgeInsets.all(16), child: body),
        ],
      ),
    ),
  );
}

class HighlightFacts extends StatelessWidget {
  const HighlightFacts({super.key, required this.facts});
  final List<({String label, String value})> facts;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final stack =
          constraints.maxWidth < 230 ||
          MediaQuery.textScalerOf(context).scale(14) > 18;
      final tiles = facts
          .map(
            (fact) => Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.canvas,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    fact.label,
                    style: AppTextStyles.caption.copyWith(fontSize: 11.5),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    fact.value,
                    style: AppTextStyles.label.copyWith(
                      fontSize: 14,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList();
      if (stack) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < tiles.length; i++) ...[
              if (i > 0) const SizedBox(height: 8),
              tiles[i],
            ],
          ],
        );
      }
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < tiles.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(child: tiles[i]),
            ],
          ],
        ),
      );
    },
  );
}

String highlightTime(DateTime date) {
  final wib = date.toUtc().add(const Duration(hours: 7));
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  return '${wib.day} ${months[wib.month - 1]} ${wib.year} · ${wib.hour.toString().padLeft(2, '0')}:${wib.minute.toString().padLeft(2, '0')} WIB';
}

String highlightDate(Object? value) {
  if (value is! String || value.trim().isEmpty) return 'Belum tersedia';
  final date = DateTime.tryParse(value);
  if (date == null) return value;
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}
