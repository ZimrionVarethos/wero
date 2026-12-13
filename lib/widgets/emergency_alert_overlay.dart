import 'package:flutter/material.dart';
import 'package:wero/theme/wero_icons.dart';

import '../models/disaster_event.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'cards/app_card.dart';
import 'notification_event_card.dart';

class EmergencyAlertOverlay extends StatelessWidget {
  const EmergencyAlertOverlay({
    super.key,
    required this.event,
    required this.onDismiss,
    required this.onOpenMap,
  });
  final DisasterEvent event;
  final VoidCallback onDismiss;
  final VoidCallback onOpenMap;

  @override
  Widget build(BuildContext context) {
    final audible = {
      'AWAS',
      'SIAGA',
      'CRITICAL',
    }.contains(event.severity.toUpperCase());
    return BlockSemantics(
      child: Material(
        color: Colors.transparent,
        child: Stack(
          children: [
            const ModalBarrier(color: Color(0xB3071B2B), dismissible: false),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Semantics(
                      scopesRoute: true,
                      explicitChildNodes: true,
                      namesRoute: true,
                      label: 'Notifikasi siaran',
                      liveRegion: true,
                      child: AppCard(
                        featured: true,
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            NotificationEventContent(
                              event: event,
                              expanded: true,
                            ),
                            const SizedBox(height: 22),
                            FilledButton.icon(
                              onPressed: onDismiss,
                              icon: Icon(
                                audible
                                    ? WeroIcons.volume_off_outlined
                                    : WeroIcons.check_circle_outline_rounded,
                              ),
                              label: Text(
                                audible
                                    ? 'Hentikan sirine · Tetap siaga'
                                    : 'Mengerti · Tetap pantau',
                                textAlign: TextAlign.center,
                              ),
                            ),
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              onPressed: onOpenMap,
                              icon: const Icon(WeroIcons.map_outlined),
                              label: const Text('Buka peta bantuan'),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Menutup notifikasi tidak mengubah status bahaya.',
                              textAlign: TextAlign.center,
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
