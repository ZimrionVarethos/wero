import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

abstract final class AtlasSurfaces {
  static BoxDecoration card({
    Color? color,
    Color? accent,
    double radius = AppRadius.card,
    bool interactive = false,
    bool featured = false,
  }) {
    final borderColor =
        accent ?? (featured || interactive ? AppColors.navy : AppColors.line);
    final borderWidth = featured ? 1.5 : 1.0;

    return BoxDecoration(
      color: color ?? AppColors.surface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor, width: borderWidth),
      boxShadow: featured
          ? const [
              BoxShadow(
                color: AppColors.navy,
                offset: Offset(0, 2),
                blurRadius: 0,
              ),
            ]
          : const [
              BoxShadow(
                color: Color(0x0A10263D),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
    );
  }
}

class AtlasScaffold extends StatelessWidget {
  const AtlasScaffold({
    super.key,
    this.appBar,
    this.body,
    this.backgroundColor,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.resizeToAvoidBottomInset,
  });

  final PreferredSizeWidget? appBar;
  final Widget? body;
  final Color? backgroundColor;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;
  final bool? resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: backgroundColor ?? AppColors.canvas,
    appBar: appBar,
    bottomNavigationBar: bottomNavigationBar,
    floatingActionButton: floatingActionButton,
    floatingActionButtonLocation: floatingActionButtonLocation,
    resizeToAvoidBottomInset: resizeToAvoidBottomInset,
    body: body == null
        ? null
        : Material(type: MaterialType.transparency, child: body!),
  );
}
