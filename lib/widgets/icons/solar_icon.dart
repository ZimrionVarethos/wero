import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Renders the same Solar Linear glyphs used by the web preview.
///
/// SVGs are bundled locally so icons remain available without network access.
class SolarIcon extends StatelessWidget {
  const SolarIcon(
    this.name, {
    super.key,
    this.size = 24,
    this.color,
    this.semanticsLabel,
  });

  final String name;
  final double size;
  final Color? color;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final iconColor = color ?? IconTheme.of(context).color ?? Colors.black;
    final icon = SvgPicture.asset(
      'assets/icons/solar/$name.svg',
      width: size,
      height: size,
      fit: BoxFit.contain,
      colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
      excludeFromSemantics: semanticsLabel == null,
      semanticsLabel: semanticsLabel,
    );

    return icon;
  }
}
