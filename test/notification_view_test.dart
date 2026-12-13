import 'dart:io';
import 'dart:ui' as ui;

import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wero/core/providers/operations_providers.dart';
import 'package:wero/core/providers/emergency_broadcast_provider.dart';
import 'package:wero/app.dart';
import 'package:wero/routing/app_router.dart';
import 'package:wero/core/providers/supabase_providers.dart';
import 'package:wero/models/disaster_event.dart';
import 'package:wero/theme/app_colors.dart';
import 'package:wero/theme/app_theme.dart';
import 'package:wero/widgets/emergency_alert_overlay.dart';
import 'package:wero/widgets/notification_event_card.dart';
import 'package:wero/widgets/notification_log_sheet.dart';

final event = DisasterEvent(
  id: 'simulation-broadcast',
  source: 'Petugas SIMULASI',
  sourceEventId: 'SIMULASI',
  disasterType: 'VOLCANO',
  severity: 'SIAGA',
  headline: 'SIMULASI arahan kesiapsiagaan wilayah',
  occurredAt: DateTime.parse('2026-12-13T01:23:00Z'),
  targetType: 'SPECIFIC',
  targetRegions: ['Wilayah SIMULASI'],
);
final user = User(
  id: 'simulation-user',
  appMetadata: {},
  userMetadata: {},
  aud: 'authenticated',
  createdAt: '2026-12-13T00:00:00Z',
);

class _BroadcastFixture extends ActiveBroadcastNotifier {
  @override
  DisasterEvent? build() => null;
  void show() => state = event;
  @override
  void dismiss() => state = null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final font = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await font.load();
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test('broadcast time is WIB regardless of device zone', () {
    expect(notificationTimeWib(event.occurredAt), '13/12/2026 · 08:23 WIB');
  });
  testWidgets(
    'notification card expands from a tray, reverses and opens the real map destination',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => Scaffold(
              body: Center(
                child: FilledButton(
                  onPressed: () => NotificationLogSheet.show(context),
                  child: const Text('Buka notifikasi'),
                ),
              ),
            ),
          ),
          GoRoute(
            path: '/evacuation',
            builder: (context, state) =>
                const Scaffold(body: Text('Peta SIMULASI')),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            supabaseClientProvider.overrideWithValue(null),
            currentUserProvider.overrideWithValue(user),
            disasterEventsProvider.overrideWith((ref) async => [event]),
          ],
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: router,
          ),
        ),
      );
      await tester.tap(find.text('Buka notifikasi'));
      await tester.pumpAndSettle();
      expect(find.byType(OpenContainer<void>), findsOneWidget);
      final container = tester.widget<OpenContainer<void>>(
        find.byType(OpenContainer<void>),
      );
      expect(container.closedColor, AppColors.surface);
      expect(container.transitionDuration.inMilliseconds, greaterThan(0));
      await tester.tap(find.text(event.headline));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 160));
      expect(tester.binding.hasScheduledFrame, isTrue);
      await tester.pumpAndSettle();
      expect(find.byType(NotificationDetailView), findsOneWidget);
      await tester.tap(find.byTooltip('Kembali ke notifikasi'));
      await tester.pumpAndSettle();
      expect(find.byType(NotificationDetailView), findsNothing);
      expect(find.text(event.headline), findsOneWidget);
      await tester.tap(find.text(event.headline));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Buka peta bantuan'));
      await tester.tap(find.text('Buka peta bantuan'));
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/evacuation');
      expect(find.text('Peta SIMULASI'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
  test('broadcast instructions and AMAN status survive serialization', () {
    final value = DisasterEvent.fromJson({
      'id': 'simulation',
      'severity': 'AMAN',
      'headline': 'SIMULASI',
      'source_payload': {
        'message': 'Instruksi SIMULASI tetap utuh.',
        'target_type': 'SPECIFIC',
        'target_region_ids': ['simulation-region'],
      },
    });
    expect(value.message, 'Instruksi SIMULASI tetap utuh.');
    expect(value.severity, 'AMAN');
    final restored = DisasterEvent.fromJson(value.toJson());
    expect(restored.message, value.message);
    expect(restored.targetType, 'SPECIFIC');
    expect(restored.targetRegionIds, ['simulation-region']);
  });

  testWidgets(
    'automatic popup animates through shared axis and opens map without a router context error',
    (tester) async {
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) =>
                const Scaffold(body: Text('Beranda SIMULASI')),
          ),
          GoRoute(
            path: '/evacuation',
            builder: (context, state) =>
                const Scaffold(body: Text('Peta SIMULASI')),
          ),
        ],
      );
      final container = ProviderContainer(
        overrides: [
          routerProvider.overrideWithValue(router),
          currentUserProvider.overrideWithValue(user),
          activeBroadcastAlertProvider.overrideWith(_BroadcastFixture.new),
          openedMagmaProvider.overrideWith((ref) => const Stream.empty()),
        ],
      );
      addTearDown(container.dispose);
      addTearDown(router.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const WeroApp()),
      );
      await tester.pumpAndSettle();
      (container.read(
        activeBroadcastAlertProvider.notifier,
      ) as _BroadcastFixture).show();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.byType(SharedAxisTransition), findsWidgets);
      await tester.pumpAndSettle();
      expect(find.byType(EmergencyAlertOverlay), findsOneWidget);
      await tester.ensureVisible(find.text('Buka peta bantuan'));
      await tester.tap(find.text('Buka peta bantuan'));
      await tester.pumpAndSettle();
      expect(find.byType(EmergencyAlertOverlay), findsNothing);
      expect(find.text('Peta SIMULASI'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  for (final width in [320.0, 390.0]) {
    testWidgets(
      'alert popup keeps readable white cards at ${width.toInt()}px',
      (tester) async {
        tester.view.physicalSize = Size(width, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final key = GlobalKey();
        var dismissed = 0;
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              home: MediaQuery(
                data: MediaQueryData(
                  size: Size(width, 844),
                  textScaler: TextScaler.linear(width == 320 ? 1.35 : 1),
                ),
                child: EmergencyAlertOverlay(
                  event: event,
                  onDismiss: () => dismissed++,
                  onOpenMap: () {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        if (Platform.environment['WERO_DESIGN_PREVIEWS'] == '1') {
          await tester.runAsync(() async {
            final image =
                await (key.currentContext!.findRenderObject()!
                        as RenderRepaintBoundary)
                    .toImage(pixelRatio: 1.5);
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            Directory('.temp/mobile-auth-preview').createSync(recursive: true);
            File('.temp/mobile-auth-preview/notification-${width.toInt()}.png')
                .writeAsBytesSync(bytes!.buffer.asUint8List());
            image.dispose();
          });
        }
        await tester.ensureVisible(find.text('Hentikan sirine · Tetap siaga'));
        await tester.tap(find.text('Hentikan sirine · Tetap siaga'));
        await tester.pump();
        expect(dismissed, 1);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
