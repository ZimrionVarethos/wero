import 'volcano_painters.dart';

import 'package:flutter/material.dart';
import 'package:wero/theme/wero_icons.dart';

import '../../theme/app_colors.dart';
import 'volcano_geometry.dart';

class VolcanoScene extends StatefulWidget {
  const VolcanoScene({super.key, required this.stop});
  final int stop;
  @override
  State<VolcanoScene> createState() => _VolcanoSceneState();
}

class _VolcanoSceneState extends State<VolcanoScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion;
  double _yaw = -.56, _pitch = .68, _zoom = 1;
  double _startYaw = 0, _startPitch = 0, _startZoom = 1;
  Offset _startFocal = Offset.zero;
  bool _playing = true;

  @override
  void initState() {
    super.initState();
    _pitch = widget.stop == 1 ? 1.05 : .68;
    _zoom = widget.stop == 1 ? 1.2 : 1;
    _motion = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
  }

  @override
  void didUpdateWidget(covariant VolcanoScene oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stop != widget.stop) {
      _yaw = -.56;
      _pitch = widget.stop == 1 ? 1.05 : .68;
      _zoom = widget.stop == 1 ? 1.2 : 1;
      _syncMotion();
    }
  }

  void _syncMotion() {
    final moving =
        [2, 3, 4].contains(widget.stop) &&
        _playing &&
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled;
    if (moving) {
      if (!_motion.isAnimating) _motion.repeat();
    } else {
      _motion.stop();
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  void _reset() => setState(() {
    _yaw = -.56;
    _pitch = widget.stop == 1 ? 1.05 : .68;
    _zoom = widget.stop == 1 ? 1.2 : 1;
  });
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Model 3D gunung rekaan. Geser untuk memutar dan cubit untuk memperbesar. Kontrol tombol juga tersedia.',
    child: AspectRatio(
      aspectRatio: 1.02,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: LayoutBuilder(
          builder: (context, box) {
            final projection = VolcanoProjection(
              size: Size(box.maxWidth, box.maxHeight),
              yaw: _yaw,
              pitch: _pitch,
              zoom: _zoom,
            );
            return Stack(
              fit: StackFit.expand,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onScaleStart: (details) {
                    _startYaw = _yaw;
                    _startPitch = _pitch;
                    _startZoom = _zoom;
                    _startFocal = details.localFocalPoint;
                  },
                  onScaleUpdate: (details) => setState(() {
                    final delta = details.localFocalPoint - _startFocal;
                    _yaw = _startYaw + delta.dx * .012;
                    _pitch = (_startPitch + delta.dy * .008).clamp(.28, 1.15);
                    _zoom = (_startZoom * details.scale).clamp(.7, 2.0);
                  }),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      RepaintBoundary(
                        child: CustomPaint(
                          painter: VolcanoTerrainPainter(
                            projection: projection,
                            stop: widget.stop,
                          ),
                        ),
                      ),
                      IgnorePointer(
                        child: RepaintBoundary(
                          child: CustomPaint(
                            painter: VolcanoHazardPainter(
                              projection: projection,
                              stop: widget.stop,
                              motion: _motion,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 14,
                  left: 14,
                  right: 14,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      child: Text(
                        'SIMULASI · GUNUNG REKAAN',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryNavy,
                          letterSpacing: .5,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 10,
                  right: 10,
                  bottom: 10,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .95),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: <Widget>[
                        IconButton(
                          tooltip: 'Putar ke kiri',
                          onPressed: () => setState(() => _yaw -= .3),
                          icon: const Icon(WeroIcons.rotate_left_rounded),
                        ),
                        IconButton(
                          tooltip: 'Putar ke kanan',
                          onPressed: () => setState(() => _yaw += .3),
                          icon: const Icon(WeroIcons.rotate_right_rounded),
                        ),
                        IconButton(
                          tooltip: 'Perkecil model',
                          onPressed: _zoom <= .7
                              ? null
                              : () => setState(
                                  () => _zoom = (_zoom - .2).clamp(.7, 2.0),
                                ),
                          icon: const Icon(WeroIcons.remove_rounded),
                        ),
                        IconButton(
                          tooltip: 'Perbesar model',
                          onPressed: _zoom >= 2
                              ? null
                              : () => setState(
                                  () => _zoom = (_zoom + .2).clamp(.7, 2.0),
                                ),
                          icon: const Icon(WeroIcons.add_rounded),
                        ),
                        IconButton(
                          tooltip: 'Atur ulang tampilan',
                          onPressed: _reset,
                          icon: const Icon(WeroIcons.restart_alt_rounded),
                        ),
                        if ([2, 3, 4].contains(widget.stop))
                          IconButton(
                            tooltip: MediaQuery.disableAnimationsOf(context)
                                ? 'Gerak minimal aktif'
                                : _playing
                                ? 'Jeda animasi'
                                : 'Putar animasi',
                            onPressed: MediaQuery.disableAnimationsOf(context)
                                ? null
                                : () => setState(() {
                                    _playing = !_playing;
                                    _syncMotion();
                                  }),
                            icon: Icon(
                              _playing
                                  ? WeroIcons.pause_rounded
                                  : WeroIcons.play_arrow_rounded,
                            ),
                          ),
                      ].map((control) => Expanded(child: control)).toList(),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}
