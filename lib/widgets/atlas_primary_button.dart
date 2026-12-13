import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:wero/theme/wero_icons.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Ikon kompas bergaris khas Wero (lingkar luar + jarum belah ketupat miring timur-laut).
class WeroCompassIcon extends StatelessWidget {
  const WeroCompassIcon({
    super.key,
    this.size = 22,
    this.color = AppColors.orange,
    this.strokeWidth = 1.8,
  });

  final double size;
  final Color color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _CompassPainter(color: color, strokeWidth: strokeWidth),
    );
  }
}

class _CompassPainter extends CustomPainter {
  const _CompassPainter({required this.color, required this.strokeWidth});

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide / 2) - strokeWidth * 0.7;

    final ringPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawCircle(center, radius, ringPaint);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(math.pi / 4);

    final tip = radius * 0.56;
    final waist = radius * 0.21;

    // Paruh utara (terisi hangat) + garis tepi tajam agar mudah dipindai
    final northHalf = Path()
      ..moveTo(0, -tip)
      ..lineTo(waist, 0)
      ..lineTo(-waist, 0)
      ..close();
    canvas.drawPath(
      northHalf,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );

    final needleOutline = Path()
      ..moveTo(0, -tip)
      ..lineTo(waist, 0)
      ..lineTo(0, tip)
      ..lineTo(-waist, 0)
      ..close();
    canvas.drawPath(needleOutline, ringPaint..strokeWidth = strokeWidth * 0.85);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CompassPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}

/// Tombol pembuka dua bagian ("Mulai" + lingkar kompas peach) dalam satu target sentuh.
class WeroMulaiButton extends StatefulWidget {
  const WeroMulaiButton({
    super.key,
    this.label = 'Mulai',
    required this.onPressed,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool expanded;

  @override
  State<WeroMulaiButton> createState() => _WeroMulaiButtonState();
}

class _WeroMulaiButtonState extends State<WeroMulaiButton> {
  bool _pressed = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final pillFill = !enabled
        ? const Color(0xFF9FB0BE)
        : (_pressed ? AppColors.navyDeep : AppColors.navy);

    final innerPill = Container(
      constraints: const BoxConstraints(minHeight: 50),
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: pillFill,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        widget.label,
        textAlign: TextAlign.center,
        style: AppTextStyles.buttonLabel.copyWith(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.onHero,
        ),
      ),
    );

    final compassDisc = Container(
      width: 50,
      height: 50,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: enabled ? AppColors.peach : const Color(0xFFE5ECEF),
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.navy, width: 1.5),
      ),
      child: WeroCompassIcon(
        size: 24,
        color: enabled ? AppColors.orange : AppColors.muted,
      ),
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor: enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowFocusHighlight: (focused) => setState(() => _focused = focused),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onPressed?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
          onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
          onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
          onTap: widget.onPressed,
          child: ExcludeSemantics(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 110),
              curve: Curves.easeOut,
              transform: Matrix4.translationValues(0, _pressed ? 2 : 0, 0),
              padding: _focused ? const EdgeInsets.all(2) : EdgeInsets.zero,
              decoration: _focused
                  ? BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.onHero, width: 2),
                    )
                  : null,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.navy, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.navy,
                      offset: Offset(0, _pressed ? 1 : 3),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Row(
                    mainAxisSize: widget.expanded
                        ? MainAxisSize.max
                        : MainAxisSize.min,
                    children: [
                      if (widget.expanded)
                        Expanded(child: innerPill)
                      else
                        innerPill,
                      const SizedBox(width: 8),
                      compassDisc,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tombol utama kapsul navy sesuai sistem desain "Merapi Saat Fajar".
class AtlasPrimaryButton extends StatelessWidget {
  const AtlasPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon = WeroIcons.arrow_forward_rounded,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final style = FilledButton.styleFrom(
      backgroundColor: AppColors.navy,
      foregroundColor: AppColors.onHero,
      disabledBackgroundColor: const Color(0xFFD5DEE4),
      disabledForegroundColor: AppColors.muted,
      minimumSize: const Size(124, 50),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
      shape: const StadiumBorder(),
      textStyle: AppTextStyles.buttonLabel,
    );

    if (icon == null) {
      return FilledButton(
        style: style,
        onPressed: onPressed,
        child: Text(label),
      );
    }

    return FilledButton.icon(
      iconAlignment: IconAlignment.end,
      style: style,
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      label: Text(label),
    );
  }
}

/// Tombol sekunder kapsul permukaan terang dengan garis navy 1 px.
class WeroSecondaryButton extends StatelessWidget {
  const WeroSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final style = OutlinedButton.styleFrom(
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.navy,
      minimumSize: const Size(112, 48),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
      side: const BorderSide(color: AppColors.navy, width: 1),
      shape: const StadiumBorder(),
      textStyle: AppTextStyles.buttonLabel.copyWith(color: AppColors.navy),
    );

    if (icon == null) {
      return OutlinedButton(
        style: style,
        onPressed: onPressed,
        child: Text(label),
      );
    }

    return OutlinedButton.icon(
      style: style,
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      label: Text(label),
    );
  }
}

/// Tombol ikon sorotan bulat peach dengan garis dan bayangan pendek navy.
class WeroHighlightIconButton extends StatelessWidget {
  const WeroHighlightIconButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.size = 50,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      child: Tooltip(
        message: label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            child: Ink(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: AppColors.peach,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.navy, width: 1.5),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.navy,
                    offset: Offset(0, 2.5),
                    blurRadius: 0,
                  ),
                ],
              ),
              child: Center(child: icon ?? const WeroCompassIcon(size: 22)),
            ),
          ),
        ),
      ),
    );
  }
}
