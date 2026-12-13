import 'package:flutter/material.dart';
import 'package:wero/theme/wero_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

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
                offset: Offset(0, 3),
                blurRadius: 0,
              ),
            ]
          : interactive
          ? const [
              BoxShadow(
                color: Color(0x2810263D),
                offset: Offset(0, 2),
                blurRadius: 0,
              ),
            ]
          : const [
              BoxShadow(
                color: Color(0x1010263D),
                offset: Offset(0, 1.5),
                blurRadius: 0,
              ),
            ],
    );
  }
}

/// Dudukan ikon bulat seragam "Merapi Saat Fajar" (peach sorotan atau canvas).
class WeroIconDisc extends StatelessWidget {
  const WeroIconDisc({
    super.key,
    required this.icon,
    this.peach = true,
    this.size = 42,
    this.iconSize = 20,
  });

  final IconData icon;
  final bool peach;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: peach ? AppColors.peach : AppColors.canvas,
        shape: BoxShape.circle,
        border: Border.all(
          color: peach ? AppColors.navy : AppColors.line,
          width: peach ? 1.2 : 1.0,
        ),
      ),
      child: Icon(
        icon,
        size: iconSize,
        color: peach ? AppColors.orange : AppColors.navy,
      ),
    );
  }
}

/// Kolom pencarian kapsul seragam di seluruh layar Wero.
class WeroSearchField extends StatelessWidget {
  const WeroSearchField({
    super.key,
    this.controller,
    required this.hintText,
    this.onChanged,
    this.onSubmitted,
    this.onClear,
    this.showClear = false,
  });

  final TextEditingController? controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClear;
  final bool showClear;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      style: AppTextStyles.body.copyWith(fontSize: 14.5),
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: AppTextStyles.caption,
        filled: true,
        fillColor: AppColors.surface,
        prefixIcon: const Icon(
          WeroIcons.search_rounded,
          size: 20,
          color: AppColors.navy,
        ),
        suffixIcon: showClear && onClear != null
            ? IconButton(
                tooltip: 'Bersihkan pencarian',
                icon: const Icon(
                  WeroIcons.close_rounded,
                  size: 18,
                  color: AppColors.muted,
                ),
                onPressed: onClear,
              )
            : null,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: const BorderSide(color: AppColors.navy, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: const BorderSide(color: AppColors.line, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: const BorderSide(color: AppColors.focus, width: 2),
        ),
      ),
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
