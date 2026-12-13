import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/providers/emergency_broadcast_provider.dart';
import '../core/providers/operations_providers.dart';
import '../routing/app_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'app_logo.dart';
import 'notification_log_sheet.dart';
import 'sos_manage_sheet.dart';

class AppHeader extends ConsumerStatefulWidget implements PreferredSizeWidget {
  const AppHeader({
    super.key,
    this.title,
    this.titleWidget,
    this.onMenuPressed,
    this.showBackButton = true,
    this.actions,
    this.prefixActions,
    this.bottom,
  });

  final String? title;
  final Widget? titleWidget;
  final VoidCallback? onMenuPressed;
  final bool showBackButton;
  final List<Widget>? actions;
  final List<Widget>? prefixActions;
  final PreferredSizeWidget? bottom;

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0.0));

  @override
  ConsumerState<AppHeader> createState() => _AppHeaderState();
}

class _AppHeaderState extends ConsumerState<AppHeader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _pulseAnimation = CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _navigateTo(BuildContext context, String route) {
    if (GoRouterState.of(context).matchedLocation == route) return;
    context.push(route);
  }

  @override
  Widget build(BuildContext context) {
    final activeSos = ref.watch(activeSosProvider).asData?.value;
    final isSosActive = activeSos != null && activeSos.isActive;

    if (isSosActive) {
      if (!_pulseController.isAnimating) {
        _pulseController.repeat(reverse: true);
      }
    } else {
      if (_pulseController.isAnimating) {
        _pulseController.stop();
        _pulseController.reset();
      }
    }

    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, _) {
        final bgColor = isSosActive
            ? Color.lerp(
                AppColors.surface,
                const Color(0xFFFFEFEF),
                _pulseAnimation.value,
              )!
            : AppColors.surface;

        final headerDecoration = isSosActive
            ? BoxDecoration(
                color: bgColor,
                border: const Border(
                  bottom: BorderSide(color: AppColors.awas, width: 2),
                  top: BorderSide(color: AppColors.awas, width: 1.5),
                ),
              )
            : BoxDecoration(
                color: bgColor,
                border: const Border(
                  bottom: BorderSide(color: AppColors.line, width: 1),
                ),
              );

        return Container(
          decoration: headerDecoration,
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            bottom: widget.bottom,
            titleSpacing: widget.showBackButton ? 0 : AppSpacing.pagePadding,
            title:
                widget.titleWidget ??
                LayoutBuilder(
                  builder: (context, constraints) {
                    final title = widget.title == null
                        ? null
                        : Text(
                            widget.title!,
                            style: AppTextStyles.screenTitle.copyWith(
                              fontSize: 16,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          );
                    if (constraints.maxWidth < 140 && title != null) {
                      return title;
                    }
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: AppLogo(height: 25),
                          ),
                        ),
                        if (title != null) ...[
                          const SizedBox(width: 10),
                          Container(
                            width: 1,
                            height: 16,
                            color: AppColors.line,
                          ),
                          const SizedBox(width: 10),
                          Flexible(child: title),
                        ],
                      ],
                    );
                  },
                ),
            leading: widget.showBackButton
                ? IconButton(
                    icon: const Icon(Icons.arrow_back_rounded, size: 21),
                    color: AppColors.navy,
                    tooltip: 'Kembali',
                    onPressed: () {
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      }
                    },
                  )
                : null,
            actions:
                widget.actions ??
                [
                  ...?widget.prefixActions,
                  if (isSosActive)
                    IconButton(
                      tooltip: 'Status SOS Darurat Aktif',
                      icon: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppColors.awas,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.awas.withValues(
                                alpha: 0.3 + 0.3 * _pulseAnimation.value,
                              ),
                              blurRadius: 6,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.priority_high_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                      onPressed: () => SosManageSheet.show(context, activeSos),
                    ),
                  IconButton(
                    icon: const Icon(Icons.history_rounded, size: 21),
                    color: AppColors.navy,
                    tooltip: 'Riwayat & Peringatan',
                    onPressed: () => _navigateTo(context, AppRoutes.statistics),
                  ),
                  IconButton(
                    icon: const Icon(Icons.map_outlined, size: 21),
                    color: AppColors.navy,
                    tooltip: 'Peta Bantuan',
                    onPressed: () => _navigateTo(context, AppRoutes.evacuation),
                  ),
                  Consumer(
                    builder: (context, ref, _) {
                      final activeAlert = ref.watch(
                        activeBroadcastAlertProvider,
                      );
                      final eventsCount =
                          ref
                              .watch(disasterEventsProvider)
                              .asData
                              ?.value
                              .length ??
                          0;
                      final hasAlert = activeAlert != null || eventsCount > 0;

                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          IconButton(
                            icon: Icon(
                              activeAlert != null
                                  ? Icons.notifications_active_outlined
                                  : Icons.notifications_outlined,
                              size: 22,
                            ),
                            color: activeAlert != null
                                ? AppColors.awas
                                : AppColors.navy,
                            tooltip: 'Log Notifikasi & Siaran',
                            onPressed:
                                widget.onMenuPressed ??
                                () => NotificationLogSheet.show(context),
                          ),
                          if (hasAlert)
                            Positioned(
                              top: 10,
                              right: 10,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: activeAlert != null
                                      ? AppColors.awas
                                      : AppColors.orange,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.surface,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ],
          ),
        );
      },
    );
  }
}
