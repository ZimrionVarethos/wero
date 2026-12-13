import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../routing/app_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'atlas_primary_button.dart';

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
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(
        AppSpacing.base,
        AppSpacing.xs,
        AppSpacing.base,
        AppSpacing.md,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.navy, width: 1.5),
          boxShadow: const [
            BoxShadow(
              color: AppColors.navy,
              offset: Offset(0, 3),
              blurRadius: 0,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
          child: Row(
            children: [
              for (final tab in AtlasTab.values)
                Flexible(
                  flex: tab == currentTab ? 22 : 10,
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
    final isCompass = tab == AtlasTab.explore;

    return Semantics(
      button: true,
      selected: selected,
      label: tab.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: AnimatedContainer(
            duration: reduced
                ? Duration.zero
                : const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            constraints: const BoxConstraints(minHeight: 46, minWidth: 44),
            padding: EdgeInsets.symmetric(
              horizontal: selected ? 10 : 2,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: selected ? AppColors.navy : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isCompass && !selected)
                  Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.peach,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.navy, width: 1.2),
                    ),
                    child: const WeroCompassIcon(
                      size: 19,
                      color: AppColors.orange,
                    ),
                  )
                else if (isCompass && selected)
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.peach,
                      shape: BoxShape.circle,
                    ),
                    child: const WeroCompassIcon(
                      size: 15,
                      color: AppColors.orange,
                      strokeWidth: 1.6,
                    ),
                  )
                else
                  Icon(
                    tab.icon,
                    color: selected ? AppColors.onHero : AppColors.navy,
                    size: 20,
                  ),
                if (selected) ...[
                  const SizedBox(width: 6),
                  Flexible(
                    child: ExcludeSemantics(
                      child: Text(
                        tab.label,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.label.copyWith(
                          color: AppColors.onHero,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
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
