import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wero/core/providers/community_providers.dart';
import 'package:wero/core/providers/supabase_providers.dart';
import 'package:wero/models/community_category.dart';
import 'package:wero/screens/community/widgets/community_filter_sheet.dart';
import 'package:wero/screens/operations/widgets/sos_dialog.dart';
import 'package:wero/theme/app_theme.dart';

class _Feed extends CommunityFeedNotifier {
  int loads = 0;
  @override
  CommunityFeedState build() => const CommunityFeedState(
    scope: 'NATIONAL',
    selectedCategoryId: 'education',
  );
  @override
  Future<void> loadInitial() async {
    loads++;
  }
}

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
    Directory('.temp/mobile-modals').createSync(recursive: true);
    File('.temp/mobile-modals/$name.png')
        .writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
  });
  for (final width in [320.0, 390.0]) {
    testWidgets(
      'SOS dialog remains usable with keyboard and large text at ${width.toInt()}px',
      (tester) async {
        tester.view.physicalSize = Size(width, 740);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetViewInsets);
        final key = GlobalKey();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [supabaseClientProvider.overrideWithValue(null)],
            child: RepaintBoundary(
              key: key,
              child: MaterialApp(
                theme: AppTheme.light,
                debugShowCheckedModeBanner: false,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: TextScaler.linear(width == 320 ? 1.35 : 1),
                  ),
                  child: child!,
                ),
                home: Builder(
                  builder: (context) => Scaffold(
                    body: Center(
                      child: FilledButton(
                        onPressed: () => showDialog<void>(
                          context: context,
                          builder: (_) => const SosConfirmationDialog(),
                        ),
                        child: const Text('Buka SOS'),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await _ready(tester);
        await tester.tap(find.text('Buka SOS'));
        await _ready(tester);
        await _capture(tester, key, 'sos-${width.toInt()}');
        await tester.enterText(find.byType(TextField), 'Patokan SIMULASI');
        tester.view.viewInsets = const FakeViewPadding(bottom: 260);
        await tester.pumpAndSettle();
        expect(find.text('Kirim SOS'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('Batal'));
        await tester.pumpAndSettle();
        expect(find.byType(SosConfirmationDialog), findsNothing);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );

    testWidgets(
      'community filter preserves draft and applies atomically at ${width.toInt()}px',
      (tester) async {
        tester.view.physicalSize = Size(width, 740);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final feed = _Feed();
        final container = ProviderContainer(
          overrides: [
            supabaseClientProvider.overrideWithValue(null),
            communityFeedProvider.overrideWith(() => feed),
            communityCategoriesProvider.overrideWith(
              (ref) async => const [
                CommunityCategory(
                  id: 'education',
                  slug: 'education',
                  name: 'Edukasi dan mitigasi',
                ),
                CommunityCategory(
                  id: 'preparation',
                  slug: 'preparation',
                  name: 'Tips kesiapsiagaan',
                ),
              ],
            ),
          ],
        );
        addTearDown(container.dispose);
        final key = GlobalKey();
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: RepaintBoundary(
              key: key,
              child: MaterialApp(
                theme: AppTheme.light,
                debugShowCheckedModeBanner: false,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: TextScaler.linear(width == 320 ? 1.35 : 1),
                  ),
                  child: child!,
                ),
                home: Builder(
                  builder: (context) => Scaffold(
                    body: Center(
                      child: FilledButton(
                        onPressed: () => CommunityFilterSheet.show(context),
                        child: const Text('Buka filter'),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await _ready(tester);
        await tester.tap(find.text('Buka filter'));
        await _ready(tester);
        await _capture(tester, key, 'filter-${width.toInt()}');
        await tester.tap(find.text('Terapkan Filter'));
        await tester.pumpAndSettle();
        expect(
          container.read(communityFeedProvider).selectedCategoryId,
          'education',
        );
        expect(feed.loads, 0);
        await tester.tap(find.text('Buka filter'));
        await _ready(tester);
        await tester.tap(find.text('Reset'));
        await tester.tap(find.byTooltip('Tutup filter'));
        await tester.pumpAndSettle();
        expect(container.read(communityFeedProvider).scope, 'NATIONAL');
        expect(
          container.read(communityFeedProvider).selectedCategoryId,
          'education',
        );
        await tester.tap(find.text('Buka filter'));
        await _ready(tester);
        await tester.tap(find.text('Reset'));
        await tester.tap(find.text('Terapkan Filter'));
        await tester.pumpAndSettle();
        expect(container.read(communityFeedProvider).scope, 'LOCAL');
        expect(
          container.read(communityFeedProvider).selectedCategoryId,
          isNull,
        );
        expect(feed.loads, 1);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}
