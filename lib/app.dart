import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'core/providers/emergency_broadcast_provider.dart';
import 'routing/app_router.dart';
import 'theme/app_theme.dart';
import 'widgets/emergency_alert_overlay.dart';
import 'services/fcm_notification_service.dart';

final openedMagmaProvider = StreamProvider<RemoteMessage>((ref) async* {
  final service = FcmNotificationService.instance;
  if (service.latestOpenedMessage != null) yield service.latestOpenedMessage!;
  yield* service.openedMessages;
});

class WeroApp extends ConsumerWidget {
  const WeroApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final activeAlert = ref.watch(activeBroadcastAlertProvider);
    ref.listen(openedMagmaProvider, (_, next) {
      final data = next.asData?.value.data;
      if (data?['kind'] == 'magma') {
        final code = data!['volcano_code'] ?? '';
        final id = data['publication_id'] ?? '';
        if (RegExp(r'^[A-Z0-9]{2,10}$').hasMatch(code)) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            router.go('/magma/$code?publication=${Uri.encodeComponent(id)}');
          });
        }
      }
    });
    return MaterialApp.router(
      title: 'Wero',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: router,
      builder: (context, child) => Stack(
        children: [
          ?child,
          Positioned.fill(
            child: IgnorePointer(
              ignoring: activeAlert == null,
              child: PageTransitionSwitcher(
                duration: Duration(
                  milliseconds: MediaQuery.disableAnimationsOf(context)
                      ? 0
                      : 320,
                ),
                reverse: activeAlert == null,
                transitionBuilder: (child, animation, secondaryAnimation) =>
                    SharedAxisTransition(
                      animation: animation,
                      secondaryAnimation: secondaryAnimation,
                      transitionType: SharedAxisTransitionType.scaled,
                      fillColor: Colors.transparent,
                      child: child,
                    ),
                child: activeAlert == null
                    ? const SizedBox.expand(key: ValueKey('no-alert'))
                    : EmergencyAlertOverlay(
                        key: ValueKey(activeAlert.id),
                        event: activeAlert,
                        onDismiss: () => ref
                            .read(activeBroadcastAlertProvider.notifier)
                            .dismiss(),
                        onOpenMap: () {
                          ref
                              .read(activeBroadcastAlertProvider.notifier)
                              .dismiss();
                          router.go(AppRoutes.evacuation);
                        },
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
