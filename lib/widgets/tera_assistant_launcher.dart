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
        : delta * (2.4 / distance.clamp(20, 150));
    if (next != _gaze) setState(() => _gaze = next);
  }

  Widget _eye(double left, double top) => Positioned(
    left: left + _gaze.dx,
    top: top + _gaze.dy,
    child: Container(
      width: 3.2,
      height: 4.5,
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(2),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Tanya Tera AI',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onPressed,
          borderRadius: BorderRadius.circular(999),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.navy, width: 1.5),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.navy,
                  offset: Offset(0, 2.5),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 14, 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    key: _head,
                    width: 38,
                    height: 34,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Image.asset(
                            'assets/images/atlas/tera-head.png',
                            excludeFromSemantics: true,
                          ),
                        ),
                        _eye(10.6, 15.2),
                        _eye(22.4, 15.0),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  ExcludeSemantics(
                    child: Text(
                      'Tera AI',
                      style: AppTextStyles.label.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
