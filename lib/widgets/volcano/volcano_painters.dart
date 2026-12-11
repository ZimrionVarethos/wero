import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import 'volcano_geometry.dart';

final volcanoMesh = VolcanoMesh();

class VolcanoTerrainPainter extends CustomPainter {
  const VolcanoTerrainPainter({required this.projection, required this.stop});
  final VolcanoProjection projection;
  final int stop;
  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFDCE8F0), Color(0xFFF5F1E7)],
        ).createShader(bounds),
    );
    canvas.drawCircle(
      Offset(size.width * .82, size.height * .17),
      26,
      Paint()..color = const Color(0xFFFFAE75),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * .5, size.height * .75),
        width: size.width * .75,
        height: size.height * .12,
      ),
      Paint()
        ..color = const Color(0x1812263F)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    final faces =
        volcanoMesh.faces
            .map(
              (face) => (
                face: face,
                depth:
                    (projection.depth(face.a) +
                        projection.depth(face.b) +
                        projection.depth(face.c)) /
                    3,
              ),
            )
            .toList()
          ..sort((a, b) => a.depth.compareTo(b.depth));
    final brush = Paint()..isAntiAlias = true;
    for (final item in faces) {
      final a = projection.project(item.face.a),
          b = projection.project(item.face.b),
          c = projection.project(item.face.c);
      final path = Path()
        ..moveTo(a.dx, a.dy)
        ..lineTo(b.dx, b.dy)
        ..lineTo(c.dx, c.dy)
        ..close();
      brush.color = item.face.color;
      brush.style = PaintingStyle.fill;
      canvas.drawPath(path, brush);
      brush.style = PaintingStyle.stroke;
      brush.strokeWidth = .35;
      canvas.drawPath(path, brush);
    }
    if (stop == 1 || stop == 5) {
      final point = stop == 1
          ? VolcanoPoint(0, volcanoElevation(0, 0) + .02, 0)
          : VolcanoPoint(1.4, volcanoElevation(1.4, 2) + .23, 2);
      if (projection.visible(point)) {
        final center = projection.project(point);
        canvas.drawCircle(
          center,
          17,
          Paint()..color = AppColors.accentOrange.withValues(alpha: .2),
        );
        canvas.drawCircle(center, 7, Paint()..color = AppColors.accentOrange);
        canvas.drawCircle(
          center,
          7,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant VolcanoTerrainPainter old) =>
      old.projection != projection || old.stop != stop;
}

class VolcanoHazardPainter extends CustomPainter {
  VolcanoHazardPainter({
    required this.projection,
    required this.stop,
    required this.motion,
  }) : super(repaint: motion);
  final VolcanoProjection projection;
  final int stop;
  final Animation<double> motion;
  @override
  void paint(Canvas canvas, Size size) {
    if (![2, 3, 4].contains(stop)) return;
    if (stop == 4) {
      Offset? previous;
      for (var step = 0; step <= 40; step++) {
        final z = .6 + step * 2.3 / 40;
        final x = math.sin(z * 2) * .2;
        final point = VolcanoPoint(x, volcanoElevation(x, z) + .04, z);
        if (!projection.visible(point)) {
          previous = null;
          continue;
        }
        final current = projection.project(point);
        if (previous != null) {
          canvas.drawLine(
            previous,
            current,
            Paint()
              ..color = const Color(0xA68B654B)
              ..strokeCap = StrokeCap.round
              ..strokeWidth = (2 + step / 9) * projection.zoom,
          );
        }
        previous = current;
      }
    }
    final particles = <({VolcanoPoint point, double radius, Color color})>[];
    for (var i = 0; i < 32; i++) {
      final u = (i / 32 + motion.value) % 1;
      late VolcanoPoint point;
      late double radius;
      late Color color;
      if (stop == 2) {
        point = VolcanoPoint(
          u * u * .8 + math.sin(i * 7) * u * .14,
          1.73 + u * 1.65,
          math.cos(i) * u * .15,
        );
        radius = .045 + u * .16;
        color = const Color(0xFF839199).withValues(alpha: .78);
      } else if (stop == 3) {
        final z = .18 + u * 2.7, x = .25 + u * .45 + math.sin(i * 9) * u * .14;
        point = VolcanoPoint(x, volcanoElevation(x, z) + .09, z);
        radius = .045 + u * .16;
        color = const Color(0xFF7C807B).withValues(alpha: .8);
      } else {
        final z = .6 + u * 2.3, x = math.sin(z * 2) * .2;
        point = VolcanoPoint(x, volcanoElevation(x, z) + .035, z);
        radius = .025 + u * .035;
        color = const Color(0xFF8B654B).withValues(alpha: .95);
      }
      if (projection.visible(point)) {
        particles.add((point: point, radius: radius, color: color));
      }
    }
    particles.sort(
      (a, b) => projection.depth(a.point).compareTo(projection.depth(b.point)),
    );
    for (final particle in particles) {
      final center = projection.project(particle.point);
      final edge = projection.project(
        VolcanoPoint(
          particle.point.x + particle.radius,
          particle.point.y,
          particle.point.z,
        ),
      );
      final radius = (center - edge).distance.clamp(2.0, 24.0);
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-.3, -.4),
            colors: [
              Color.lerp(particle.color, Colors.white, .25)!,
              particle.color,
            ],
          ).createShader(Rect.fromCircle(center: center, radius: radius)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant VolcanoHazardPainter old) =>
      old.projection != projection || old.stop != stop;
}
