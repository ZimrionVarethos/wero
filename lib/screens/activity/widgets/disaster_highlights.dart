import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/operations_providers.dart';
import '../../../core/providers/highlight_providers.dart';
import '../../../widgets/content_carousel.dart';
import 'official_highlight_cards.dart';

class DisasterHighlights extends ConsumerStatefulWidget {
  const DisasterHighlights({super.key});

  @override
  ConsumerState<DisasterHighlights> createState() => _DisasterHighlightsState();
}

class _DisasterHighlightsState extends ConsumerState<DisasterHighlights> {
  bool _quakeActivated = false;

  @override
  Widget build(BuildContext context) {
    final quake = _quakeActivated ? ref.watch(highlightQuakeProvider) : null;
    final bulletins = officialHighlightBulletins(
      ref.watch(disasterEventsProvider).asData?.value ?? [],
    );
    return ContentCarousel(
      itemCount: 2 + bulletins.length,
      onPageChanged: (index) {
        if (index == 1 && !_quakeActivated) {
          setState(() => _quakeActivated = true);
        }
      },
      itemBuilder: (context, index) => switch (index) {
        0 => const MagmaHighlightCard(key: ValueKey('highlight-magma')),
        1 => QuakeHighlightCard(
          key: const ValueKey('highlight-quake'),
          quake: quake,
          onRetry: () => ref.invalidate(highlightQuakeProvider),
        ),
        _ => BulletinHighlightCard(
          key: ValueKey(bulletins[index - 2].id),
          event: bulletins[index - 2],
        ),
      },
    );
  }
}
