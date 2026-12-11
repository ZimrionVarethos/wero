import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wero/theme/app_theme.dart';
import 'package:wero/widgets/volcano/volcano_geometry.dart';
import 'package:wero/widgets/volcano/volcano_painters.dart';
import 'package:wero/widgets/volcano/volcano_scene.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'volcano mesh has a crater, bounded complexity and finite 3D vertices',
    () {
      final mesh = VolcanoMesh();
      expect(mesh.faces.length, inInclusiveRange(900, 1600));
      expect(volcanoElevation(0, 0), lessThan(volcanoElevation(.3, 0)));
      for (final face in mesh.faces) {
        for (final p in [face.a, face.b, face.c]) {
          expect(p.x.isFinite && p.y.isFinite && p.z.isFinite, isTrue);
          for (final yaw in [0.0, 1.5, 3.0]) {
            final screen = VolcanoProjection(
              size: const Size(280, 280),
              yaw: yaw,
              pitch: .7,
              zoom: 2,
            ).project(p);
            expect(screen.dx.isFinite && screen.dy.isFinite, isTrue);
          }
        }
      }
    },
  );
  testWidgets(
    'native 3D controls clamp zoom, rotate, reset and respect reduced motion on a small display',
    (tester) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: const Scaffold(
              body: Padding(
                padding: EdgeInsets.all(20),
                child: VolcanoScene(stop: 2),
              ),
            ),
          ),
        ),
      );
      await tester.runAsync(() async {
        await GoogleFonts.pendingFonts();
      });
      await tester.pumpAndSettle();
      VolcanoProjection pose() =>
          (tester
                      .widget<CustomPaint>(
                        find.byWidgetPredicate(
                          (w) =>
                              w is CustomPaint &&
                              w.painter is VolcanoTerrainPainter,
                        ),
                      )
                      .painter!
                  as VolcanoTerrainPainter)
              .projection;
      final yaw = pose().yaw;
      await tester.tap(find.byTooltip('Putar ke kanan'));
      await tester.pump();
      expect(pose().yaw, isNot(yaw));
      for (var i = 0; i < 12; i++) {
        await tester.tap(find.byTooltip('Perbesar model'));
        await tester.pump();
      }
      expect(pose().zoom, 2);
      for (var i = 0; i < 12; i++) {
        await tester.tap(find.byTooltip('Perkecil model'));
        await tester.pump();
      }
      expect(pose().zoom, .7);
      await tester.tap(find.byTooltip('Atur ulang tampilan'));
      await tester.pump();
      expect(pose().zoom, 1);
      final before = pose().yaw;
      await tester.drag(find.byType(VolcanoScene), const Offset(55, 0));
      await tester.pump();
      expect(pose().yaw, isNot(before));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
