import 'dart:math' as math;
import 'dart:ui';

class VolcanoPoint {
  const VolcanoPoint(this.x, this.y, this.z);
  final double x;
  final double y;
  final double z;
}

class VolcanoFace {
  const VolcanoFace(this.a, this.b, this.c, this.color);
  final VolcanoPoint a;
  final VolcanoPoint b;
  final VolcanoPoint c;
  final Color color;
}

double volcanoElevation(double x, double z) {
  final radius = math.sqrt(x * x + z * z);
  final ridge =
      math.sin(math.atan2(z, x) * 9 + radius * 3) * .055 * math.min(radius, 1);
  final cone = math.max(.025, 2.05 - radius * .82 + ridge);
  return cone - .55 * math.exp(-radius * radius / .055);
}

class VolcanoMesh {
  VolcanoMesh() {
    const steps = 22;
    const width = 6.2;
    for (var row = 0; row < steps; row++) {
      for (var col = 0; col < steps; col++) {
        final x = -width / 2 + col * width / steps;
        final z = -width / 2 + row * width / steps;
        final side = width / steps;
        final a = _land(x, z),
            b = _land(x + side, z),
            c = _land(x + side, z + side),
            d = _land(x, z + side);
        final height = (a.y + b.y + c.y + d.y) / 4;
        final color = height > 1.55
            ? const Color(0xFF526679)
            : height > .65
            ? const Color(0xFF6B8D85)
            : const Color(0xFFA9B9A4);
        _quad(a, d, c, b, color);
      }
    }
    _quad(
      const VolcanoPoint(-3.1, -.14, 3.1),
      const VolcanoPoint(3.1, -.14, 3.1),
      _land(3.1, 3.1),
      _land(-3.1, 3.1),
      const Color(0xFF738D93),
    );
    _quad(
      const VolcanoPoint(3.1, -.14, 3.1),
      const VolcanoPoint(3.1, -.14, -3.1),
      _land(3.1, -3.1),
      _land(3.1, 3.1),
      const Color(0xFF738D93),
    );
    _quad(
      const VolcanoPoint(3.1, -.14, -3.1),
      const VolcanoPoint(-3.1, -.14, -3.1),
      _land(-3.1, -3.1),
      _land(3.1, -3.1),
      const Color(0xFF738D93),
    );
    _quad(
      const VolcanoPoint(-3.1, -.14, -3.1),
      const VolcanoPoint(-3.1, -.14, 3.1),
      _land(-3.1, 3.1),
      _land(-3.1, -3.1),
      const Color(0xFF738D93),
    );
    for (var i = 0; i < 30; i++) {
      final z = .55 + i * .08;
      final x = math.sin(z * 2) * .2;
      final nextZ = z + .08, nextX = math.sin(nextZ * 2) * .2;
      _quad(
        _land(x - .035, z, .015),
        _land(x + .035, z, .015),
        _land(nextX + .035, nextZ, .015),
        _land(nextX - .035, nextZ, .015),
        const Color(0xFF91BCCA),
      );
    }
    for (var i = 0; i < 10; i++) {
      final x = (i.isEven ? -1 : 1) * (1.25 + (i % 3) * .42);
      final z = 1.55 + (i ~/ 2) * .25;
      _house(x, z);
    }
    for (var i = 0; i < 24; i++) {
      final angle = i * 2.4;
      final radius = 1.75 + (i % 4) * .3;
      final x = math.sin(angle) * radius, z = math.cos(angle) * radius;
      final y = volcanoElevation(x, z);
      final tip = VolcanoPoint(x, y + .29, z);
      const green = Color(0xFF355A56);
      _triangle(
        VolcanoPoint(x - .09, y, z - .06),
        tip,
        VolcanoPoint(x + .09, y, z - .06),
        green,
      );
      _triangle(
        VolcanoPoint(x + .09, y, z - .06),
        tip,
        VolcanoPoint(x, y, z + .1),
        green,
      );
      _triangle(
        VolcanoPoint(x, y, z + .1),
        tip,
        VolcanoPoint(x - .09, y, z - .06),
        green,
      );
    }
  }

  final List<VolcanoFace> faces = [];
  VolcanoPoint _land(double x, double z, [double offset = 0]) =>
      VolcanoPoint(x, volcanoElevation(x, z) + offset, z);
  void _triangle(VolcanoPoint a, VolcanoPoint b, VolcanoPoint c, Color base) {
    final ux = b.x - a.x,
        uy = b.y - a.y,
        uz = b.z - a.z,
        vx = c.x - a.x,
        vy = c.y - a.y,
        vz = c.z - a.z;
    final nx = uy * vz - uz * vy,
        ny = uz * vx - ux * vz,
        nz = ux * vy - uy * vx;
    final norm = math.sqrt(nx * nx + ny * ny + nz * nz);
    final light = norm == 0
        ? .8
        : (.72 + .22 * (nx * .35 + ny * .8 + nz * .45) / norm).clamp(.5, 1.0);
    faces.add(
      VolcanoFace(
        a,
        b,
        c,
        Color.fromARGB(
          255,
          (base.r * 255 * light).round(),
          (base.g * 255 * light).round(),
          (base.b * 255 * light).round(),
        ),
      ),
    );
  }

  void _quad(
    VolcanoPoint a,
    VolcanoPoint b,
    VolcanoPoint c,
    VolcanoPoint d,
    Color color,
  ) {
    _triangle(a, b, c, color);
    _triangle(a, c, d, color);
  }

  void _house(double x, double z) {
    final y = volcanoElevation(x, z) + .015;
    final a = VolcanoPoint(x - .12, y, z - .1),
        b = VolcanoPoint(x + .12, y, z - .1),
        c = VolcanoPoint(x + .12, y, z + .1),
        d = VolcanoPoint(x - .12, y, z + .1);
    final at = VolcanoPoint(a.x, y + .16, a.z),
        bt = VolcanoPoint(b.x, y + .16, b.z),
        ct = VolcanoPoint(c.x, y + .16, c.z),
        dt = VolcanoPoint(d.x, y + .16, d.z);
    const wall = Color(0xFFFFF6E7), roof = Color(0xFFE87A3D);
    _quad(a, b, bt, at, wall);
    _quad(b, c, ct, bt, wall);
    _quad(c, d, dt, ct, wall);
    _quad(d, a, at, dt, wall);
    final left = VolcanoPoint(x - .15, y + .28, z),
        right = VolcanoPoint(x + .15, y + .28, z);
    _quad(at, bt, right, left, roof);
    _quad(dt, left, right, ct, roof);
    _triangle(at, left, dt, roof);
    _triangle(bt, ct, right, roof);
  }
}

class VolcanoProjection {
  const VolcanoProjection({
    required this.size,
    required this.yaw,
    required this.pitch,
    required this.zoom,
  });
  final Size size;
  final double yaw;
  final double pitch;
  final double zoom;
  double depth(VolcanoPoint point) =>
      (point.y - .65) * math.sin(pitch) +
      (-point.x * math.sin(yaw) + point.z * math.cos(yaw)) * math.cos(pitch);
  Offset project(VolcanoPoint point) {
    final x = point.x * math.cos(yaw) + point.z * math.sin(yaw);
    final z = -point.x * math.sin(yaw) + point.z * math.cos(yaw);
    final y = (point.y - .65) * math.cos(pitch) - z * math.sin(pitch);
    final perspective = 8 / (8 - depth(point)).clamp(1.0, 20.0);
    final scale = math.min(size.width, size.height) * .125 * zoom;
    return Offset(
      size.width * .5 + x * scale * perspective,
      size.height * .56 - y * scale * perspective,
    );
  }

  bool visible(VolcanoPoint point) {
    final camera = VolcanoPoint(
      -math.sin(yaw) * math.cos(pitch) * 8,
      .65 + math.sin(pitch) * 8,
      math.cos(yaw) * math.cos(pitch) * 8,
    );
    for (var i = 1; i < 9; i++) {
      final t = i / 10;
      final x = point.x + (camera.x - point.x) * t,
          z = point.z + (camera.z - point.z) * t,
          y = point.y + (camera.y - point.y) * t;
      if (x.abs() < 3.1 && z.abs() < 3.1 && volcanoElevation(x, z) > y + .05) {
        return false;
      }
    }
    return true;
  }
}
