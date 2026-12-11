import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../routing/app_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

enum AtlasTab {
  home(AppRoutes.activity, 'Beranda', Icons.home_outlined),
  map(AppRoutes.evacuation, 'Peta', Icons.map_outlined),
  explore(AppRoutes.explore, 'Explore', Icons.explore_outlined),
  community(AppRoutes.community, 'Komunitas', Icons.forum_outlined),
  profile(AppRoutes.profile, 'Profil', Icons.person_outline_rounded);

  const AtlasTab(this.route, this.label, this.icon);

  final String route;
  final String label;
  final IconData icon;
}

/// Shared Atlas destination dock.
class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({super.key, this.currentTab});

  final AtlasTab? currentTab;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Material(
        color: AppColors.surfaceWhite,
        elevation: 2,
        shape: const StadiumBorder(
          side: BorderSide(color: AppColors.primaryNavy),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            mainAxisSize: MainAxisSize.max,
            children: [
              for (final tab in AtlasTab.values)
                _AtlasDestination(
                  tab: tab,
                  selected: tab == currentTab,
                  onTap: () {
                    if (tab != currentTab) context.go(tab.route);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AtlasDestination extends StatelessWidget {
  const _AtlasDestination({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final AtlasTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final resizeDuration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 280);
    final colorDuration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 240);
    final iconDuration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 220);
    final labelDuration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 160);
    final iconColor = selected
        ? AppColors.surfaceWhite
        : tab == AtlasTab.explore
        ? AppColors.accentOrange
        : AppColors.primaryNavy;

    return Semantics(
      button: true,
      selected: selected,
      label: tab.label,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: AnimatedSize(
          duration: resizeDuration,
          curve: Curves.easeOutCubic,
          alignment: Alignment.center,
          child: InkWell(
            borderRadius: BorderRadius.circular(28),
            onTap: onTap,
            child: AnimatedContainer(
              duration: colorDuration,
              curve: Curves.easeOutCubic,
              height: 48,
              padding: EdgeInsets.symmetric(
                horizontal: tab == AtlasTab.explore && !selected
                    ? AppSpacing.xs / 2
                    : selected
                    ? AppSpacing.sm
                    : AppSpacing.md,
              ),
              decoration: BoxDecoration(
                color: selected ? AppColors.primaryNavy : Colors.transparent,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedScale(
                    scale: selected ? 1.06 : 1,
                    duration: iconDuration,
                    curve: Curves.easeOutBack,
                    child: Transform.translate(
                      offset: Offset(
                        0,
                        tab == AtlasTab.explore && !selected ? -4 : 0,
                      ),
                      child: tab == AtlasTab.explore && !selected
                          ? Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFE0CC),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.primaryNavy,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: AppColors.primaryNavy,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Icon(
                                tab.icon,
                                color: AppColors.accentOrange,
                                size: 20,
                              ),
                            )
                          : Icon(tab.icon, color: iconColor, size: 20),
                    ),
                  ),
                  ClipRect(
                    child: AnimatedAlign(
                      alignment: Alignment.centerLeft,
                      widthFactor: selected ? 1 : 0,
                      duration: colorDuration,
                      curve: Curves.easeOutCubic,
                      child: Padding(
                        padding: const EdgeInsets.only(left: AppSpacing.xs),
                        child: AnimatedOpacity(
                          opacity: selected ? 1 : 0,
                          duration: labelDuration,
                          child: ExcludeSemantics(
                            child: Text(
                              tab.label,
                              maxLines: 1,
                              softWrap: false,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: AppColors.surfaceWhite,
                                    fontWeight: FontWeight.w800,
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
          ),
        ),
      ),
    );
  }
}
