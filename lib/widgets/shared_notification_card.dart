import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/providers/supabase_providers.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

class SharedNotificationCard extends StatelessWidget {
  const SharedNotificationCard({
    super.key,
    required this.child,
    required this.detailBuilder,
  });
  final Widget child;
  final Widget Function(BuildContext context, VoidCallback close) detailBuilder;

  @override
  Widget build(BuildContext context) => OpenContainer<void>(
    transitionType: ContainerTransitionType.fadeThrough,
    transitionDuration: Duration(
      milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 420,
    ),
    closedElevation: 0,
    openElevation: 0,
    closedColor: AppColors.surface,
    openColor: AppColors.canvas,
    middleColor: AppColors.surface,
    closedShape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.card),
      side: const BorderSide(color: AppColors.navy),
    ),
    tappable: false,
    useRootNavigator: true,
    closedBuilder: (context, open) => InkWell(
      borderRadius: BorderRadius.circular(AppRadius.card),
      onTap: open,
      child: child,
    ),
    openBuilder: (context, close) => _NotificationSessionGuard(
      close: () => close(),
      builder: (context) => detailBuilder(context, () => close()),
    ),
  );
}

class _NotificationSessionGuard extends ConsumerWidget {
  const _NotificationSessionGuard({required this.close, required this.builder});
  final VoidCallback close;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    if (user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) close();
      });
      return const SizedBox.shrink();
    }
    return builder(context);
  }
}
