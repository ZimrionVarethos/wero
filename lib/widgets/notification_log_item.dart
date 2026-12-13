import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:wero/theme/wero_icons.dart';

import '../models/disaster_event.dart';
import '../routing/app_router.dart';
import '../theme/app_colors.dart';
import 'notification_event_card.dart';
import 'shared_notification_card.dart';

class NotificationLogItem extends StatelessWidget {
  const NotificationLogItem({
    super.key,
    required this.event,
    required this.onDismissed,
  });
  final DisasterEvent event;
  final VoidCallback onDismissed;

  @override
  Widget build(BuildContext context) {
    final router = GoRouter.of(context);
    return Dismissible(
      key: ValueKey('notif-${event.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismissed(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: AppColors.awas,
          borderRadius: BorderRadius.circular(22),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(WeroIcons.delete_outline_rounded, color: Colors.white),
            SizedBox(width: 8),
            Text(
              'Hapus',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      child: SharedNotificationCard(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: NotificationEventContent(event: event),
        ),
        detailBuilder: (context, close) => NotificationDetailView(
          event: event,
          onClose: close,
          onOpenMap: () {
            close();
            router.go(AppRoutes.evacuation);
          },
        ),
      ),
    );
  }
}
