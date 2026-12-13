import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum SolarSymbol { mountain, pulse, waves, arrow, chevron }

class SolarIcon extends StatelessWidget {
  const SolarIcon(this.symbol, {super.key, this.size = 24, this.color});

  final SolarSymbol symbol;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/icons/solar/${symbol.name}.svg',
    width: size,
    height: size,
    colorFilter: ColorFilter.mode(
      color ?? IconTheme.of(context).color ?? Colors.black,
      BlendMode.srcIn,
    ),
    excludeFromSemantics: true,
  );
}
