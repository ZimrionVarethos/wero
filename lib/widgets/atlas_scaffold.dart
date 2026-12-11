import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

abstract final class AtlasSurfaces {
  static BoxDecoration card({
    Color? color,
    Color? accent,
    double radius = 22,
  }) => BoxDecoration(
    color: color,
    gradient: color == null
        ? const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, Color(0xFFFFFCF7)],
          )
        : null,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(
      color: accent?.withValues(alpha: .28) ?? const Color(0xFFE1DDD6),
    ),
    boxShadow: const [
      BoxShadow(color: Color(0x0912263F), blurRadius: 20, offset: Offset(0, 7)),
    ],
  );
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
    backgroundColor: backgroundColor ?? AppColors.backgroundCream,
    appBar: appBar,
    bottomNavigationBar: bottomNavigationBar,
    floatingActionButton: floatingActionButton,
    floatingActionButtonLocation: floatingActionButtonLocation,
    resizeToAvoidBottomInset: resizeToAvoidBottomInset,
    body: Stack(
      fit: StackFit.expand,
      children: [
        const Positioned.fill(
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: RepaintBoundary(
                child: CustomPaint(painter: _AtlasBackdropPainter()),
              ),
            ),
          ),
        ),
        if (body != null)
          Material(type: MaterialType.transparency, child: body!),
      ],
    ),
  );
}

class _AtlasBackdropPainter extends CustomPainter {
  const _AtlasBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFBF4), Color(0xFFF4F2EE), Color(0xFFEDF1F3)],
        ).createShader(bounds),
    );
    final glow = Paint()..color = const Color(0x14E8590C);
    canvas.drawCircle(
      Offset(size.width * .96, size.height * .10),
      size.width * .44,
      glow,
    );
    for (var band = 0; band < 2; band++) {
      for (var line = 0; line < 5; line++) {
        final y = size.height * (band == 0 ? .18 : .82) + line * 10;
        final path = Path()
          ..moveTo(-30, y + 45)
          ..cubicTo(
            size.width * .25,
            y - 55,
            size.width * .58,
            y + 80,
            size.width + 30,
            y - 25,
          );
        canvas.drawPath(
          path,
          Paint()
            ..color =
                (line.isEven ? AppColors.accentOrange : AppColors.primaryNavy)
                    .withValues(alpha: .065)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _AtlasBackdropPainter oldDelegate) => false;
}
