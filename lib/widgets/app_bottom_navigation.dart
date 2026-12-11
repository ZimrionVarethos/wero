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

class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({super.key, this.currentTab});
  final AtlasTab? currentTab;
  @override
  Widget build(BuildContext context) => SafeArea(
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
          children: [
            for (final tab in AtlasTab.values)
              Flexible(
                flex: tab == currentTab ? 2 : 1,
                child: _AtlasDestination(
                  tab: tab,
                  selected: tab == currentTab,
                  onTap: () {
                    if (tab != currentTab) context.go(tab.route);
                  },
                ),
              ),
          ],
        ),
      ),
    ),
  );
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
    final reduced = MediaQuery.disableAnimationsOf(context);
    final explore = tab == AtlasTab.explore && !selected;
    return Semantics(
      button: true,
      selected: selected,
      label: tab.label,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(28),
          child: AnimatedContainer(
            duration: reduced
                ? Duration.zero
                : const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            height: 48,
            padding: EdgeInsets.symmetric(horizontal: explore ? 2 : 8),
            decoration: BoxDecoration(
              color: selected ? AppColors.primaryNavy : Colors.transparent,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.max,
              children: [
                if (explore)
                  Transform.translate(
                    offset: const Offset(0, -4),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE0CC),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primaryNavy),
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
                    ),
                  )
                else
                  Icon(
                    tab.icon,
                    color: selected ? Colors.white : AppColors.primaryNavy,
                    size: 20,
                  ),
                if (selected) ...[
                  const SizedBox(width: 4),
                  Flexible(
                    child: ExcludeSemantics(
                      child: Text(
                        tab.label,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
