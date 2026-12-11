import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class TeraAssistantLauncher extends StatefulWidget {
  const TeraAssistantLauncher({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  State<TeraAssistantLauncher> createState() => _TeraAssistantLauncherState();
}

class _TeraAssistantLauncherState extends State<TeraAssistantLauncher> {
  final _head = GlobalKey();
  Offset _gaze = Offset.zero;

  @override
  void initState() {
    super.initState();
    GestureBinding.instance.pointerRouter.addGlobalRoute(_follow);
  }

  @override
  void dispose() {
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_follow);
    super.dispose();
  }

  void _follow(PointerEvent event) {
    if (event is! PointerHoverEvent && event is! PointerRemovedEvent) return;
    if (event.kind != PointerDeviceKind.mouse) return;
    final box = _head.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) return;
    final delta =
        box.globalToLocal(event.position) - box.size.center(Offset.zero);
    final distance = delta.distance;
    final next = event is PointerRemovedEvent || distance > 150
        ? Offset.zero
        : delta * (3 / distance.clamp(20, 150));
    if (next != _gaze) setState(() => _gaze = next);
  }

  Widget _eye(double left, double top) => Positioned(
    left: left + _gaze.dx,
    top: top + _gaze.dy,
    child: Container(
      width: 4.2,
      height: 6,
      decoration: BoxDecoration(
        color: AppColors.primaryNavy,
        borderRadius: BorderRadius.circular(3),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: widget.onPressed,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            key: _head,
            width: 60,
            height: 54,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.asset(
                    'assets/images/atlas/tera-head.png',
                    excludeFromSemantics: true,
                  ),
                ),
                _eye(16.7, 24.2),
                _eye(35.5, 23.8),
              ],
            ),
          ),
          Text('Tera AI', style: AppTextStyles.label),
        ],
      ),
    );
  }
}
