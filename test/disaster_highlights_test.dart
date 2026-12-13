import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wero/core/providers/highlight_providers.dart';
import 'package:wero/core/providers/magma_providers.dart';
import 'package:wero/core/providers/operations_providers.dart';
import 'package:wero/core/providers/supabase_providers.dart';
import 'package:wero/models/bmkg_quake.dart';
import 'package:wero/models/disaster_event.dart';
import 'package:wero/models/magma_data.dart';
import 'package:wero/screens/activity/widgets/disaster_highlights.dart';
import 'package:wero/screens/activity/widgets/official_highlight_cards.dart';
import 'package:wero/theme/app_theme.dart';
import 'package:wero/widgets/content_carousel.dart';

final _quake = BmkgQuake(
  tanggal: '13 Des 2026',
  jam: '20:00:00 WIB',
  dateTime: DateTime.utc(2026, 12, 13, 13),
  coordinates: '-1.50,120.00',
  latitude: -1.5,
  longitude: 120,
  magnitude: 7.5,
  kedalaman: '10 km',
  wilayah: 'Wilayah SIMULASI untuk pemeriksaan tampilan, bukan kejadian nyata',
  potensi: 'Tidak berpotensi tsunami',
  isStale: true,
);

MagmaData _catalog({bool empty = false, bool stale = false}) => MagmaData(
  items: empty
      ? []
      : [
          {
            'code': 'SIM',
            'name': 'Gunung Simulasi',
            'province': 'Provinsi Simulasi',
            'activityLevel': 2,
            'activityLabel': 'Level II (Waspada)',
            'statusSince': '2026-12-12',
          },
        ],
  fetchedAt: DateTime.utc(2026, 12, 13, 13, 15),
  expiresAt: DateTime.utc(2030),
  stale: stale,
  offline: stale,
);

Future<void> _ready(WidgetTester tester) async {
  await tester.pump();
  await tester.runAsync(() async => GoogleFonts.pendingFonts());
  await tester.pumpAndSettle();
}

Future<void> _capture(WidgetTester tester, GlobalKey key, String name) async {
  if (Platform.environment['WERO_DESIGN_PREVIEWS'] != '1') return;
  await tester.runAsync(() async {
    final image =
        await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary)
            .toImage(pixelRatio: 1.5);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    Directory('.temp/sorotan-preview').createSync(recursive: true);
    File('.temp/sorotan-preview/$name.png')
        .writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  for (final width in [320.0, 390.0]) {
    testWidgets(
      'MAGMA leads, BMKG loads lazily and shows raw source data at ${width.toInt()}px',
      (tester) async {
        tester.view.physicalSize = Size(width, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        var magmaFetches = 0, quakeFetches = 0;
        final key = GlobalKey();
        final router = GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => const Scaffold(
                body: SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: DisasterHighlights(),
                  ),
                ),
              ),
            ),
            GoRoute(
              path: '/magma/:code',
              builder: (_, state) => Scaffold(
                body: Text('Laporan ${state.pathParameters['code']}'),
              ),
            ),
          ],
        );
        addTearDown(router.dispose);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              supabaseClientProvider.overrideWithValue(null),
              disasterEventsProvider.overrideWith(
                (ref) async => [
                  DisasterEvent(
                    id: 'sim-landslide',
                    source: 'PVMBG',
                    sourceEventId: 'sim-landslide-1',
                    disasterType: 'Gerakan tanah',
                    severity: 'INFO',
                    headline: 'Buletin SIMULASI gerakan tanah',
                    sourceUrl: 'https://magma.esdm.go.id/laporan/simulasi',
                  ),
                ],
              ),
              magmaVolcanoesProvider.overrideWith((ref) async {
                magmaFetches++;
                return _catalog();
              }),
              highlightQuakeProvider.overrideWith((ref) async {
                quakeFetches++;
                return _quake;
              }),
            ],
            child: RepaintBoundary(
              key: key,
              child: MaterialApp.router(
                theme: AppTheme.light,
                routerConfig: router,
                debugShowCheckedModeBanner: false,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    disableAnimations: true,
                    textScaler: TextScaler.linear(width == 320 ? 1.35 : 1),
                  ),
                  child: child!,
                ),
              ),
            ),
          ),
        );
        await _ready(tester);
        expect(find.text('1/3'), findsOneWidget);
        expect(find.text('Gunung Simulasi'), findsOneWidget);
        expect(find.text('Level II (Waspada)'), findsOneWidget);
        expect(quakeFetches, 0);
        expect(magmaFetches, 1);
        expect(tester.takeException(), isNull);
        await _capture(tester, key, 'magma-${width.toInt()}');
        await tester.pump(const Duration(seconds: 20));
        expect(find.text('1/3'), findsOneWidget);
        expect(quakeFetches, 0);
        await tester.tap(find.byTooltip('Sorotan berikutnya'));
        await tester.pumpAndSettle();
        expect(find.text('2/3'), findsOneWidget);
        expect(quakeFetches, 1);
        expect(find.text('Tidak berpotensi tsunami'), findsOneWidget);
        expect(
          find.textContaining('Kejadian · 13 Des 2026 · 20:00 WIB'),
          findsOneWidget,
        );
        expect(find.textContaining('Salinan tersimpan'), findsOneWidget);
        final card = find.byType(QuakeHighlightCard);
        expect(
          find.descendant(of: card, matching: find.text('AWAS')),
          findsNothing,
        );
        expect(
          find.descendant(of: card, matching: find.text('AMAN')),
          findsNothing,
        );
        expect(tester.takeException(), isNull);
        await _capture(tester, key, 'quake-${width.toInt()}');
        await tester.ensureVisible(find.text('Detail gempa'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Detail gempa'));
        await tester.pumpAndSettle();
        expect(find.text('Koordinat: -1.50,120.00'), findsOneWidget);
        expect(find.text('AWAS'), findsNothing);
        await tester.tap(find.text('Tutup'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Sorotan berikutnya'));
        await tester.pumpAndSettle();
        expect(find.text('3/3'), findsOneWidget);
        await tester.tap(find.byTooltip('Sorotan sebelumnya'));
        await tester.pumpAndSettle();
        expect(quakeFetches, 1);
        await tester.tap(find.byTooltip('Sorotan sebelumnya'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Sorotan berikutnya'));
        await tester.pumpAndSettle();
        expect(quakeFetches, 1);
        await tester.tap(find.byTooltip('Sorotan sebelumnya'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Lihat laporan'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Lihat laporan'));
        await tester.pumpAndSettle();
        expect(find.text('Laporan SIM'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  testWidgets(
    'empty MAGMA and failed quake show no invented data and allow explicit retry',
    (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            supabaseClientProvider.overrideWithValue(null),
            disasterEventsProvider.overrideWith((ref) async => []),
            magmaVolcanoesProvider.overrideWith(
              (ref) async => _catalog(empty: true),
            ),
            highlightQuakeProvider.overrideWith((ref) async {
              if (++calls == 1) throw Exception('SIMULASI offline');
              return _quake;
            }),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(
              body: SingleChildScrollView(child: DisasterHighlights()),
            ),
          ),
        ),
      );
      await _ready(tester);
      expect(
        find.text('Belum ada laporan gunung yang tersedia.'),
        findsOneWidget,
      );
      expect(find.text('Level I (Normal)'), findsNothing);
      await tester.tap(find.byTooltip('Sorotan berikutnya'));
      await tester.pumpAndSettle();
      expect(find.text('Data gempa belum dapat dimuat.'), findsOneWidget);
      await tester.tap(find.text('Coba lagi'));
      await tester.pumpAndSettle();
      expect(calls, 2);
      expect(find.text('Tidak berpotensi tsunami'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  test(
    'other bulletins must identify a trusted source and official report URL',
    () {
      DisasterEvent event(String id, String source, String url) =>
          DisasterEvent(
            id: id,
            source: source,
            sourceEventId: id,
            disasterType: 'Gerakan tanah',
            severity: 'AWAS',
            headline: 'Buletin SIMULASI',
            sourceUrl: url,
          );
      final valid = event(
        'official',
        'PVMBG',
        'https://magma.esdm.go.id/laporan/simulasi',
      );
      expect(
        officialHighlightBulletins([
          valid,
          valid,
          event(
            'fake',
            'Komunitas',
            'https://magma.esdm.go.id/laporan/simulasi',
          ),
          event(
            'wrong-host',
            'MAGMA',
            'https://magma.esdm.go.id.evil.test/report',
          ),
          event('http', 'PVMBG', 'http://magma.esdm.go.id/report'),
          event(
            'credentials',
            'PVMBG',
            'https://user:pass@magma.esdm.go.id/report',
          ),
        ]),
        [valid],
      );
    },
  );

  testWidgets('carousel returns to MAGMA when optional bulletins disappear', (
    tester,
  ) async {
    var count = 3;
    late StateSetter change;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              change = setState;
              return ContentCarousel(
                itemCount: count,
                itemBuilder: (_, index) => SizedBox(
                  height: 120.0 + index * 40,
                  child: Text('Slide $index'),
                ),
              );
            },
          ),
        ),
      ),
    );
    await _ready(tester);
    await tester.tap(find.byTooltip('Sorotan berikutnya'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Sorotan berikutnya'));
    await tester.pumpAndSettle();
    expect(find.text('3/3'), findsOneWidget);
    change(() => count = 2);
    await tester.pumpAndSettle();
    expect(find.text('1/2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
