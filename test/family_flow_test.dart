import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wero/core/errors/app_exceptions.dart';
import 'package:wero/core/providers/family_providers.dart';
import 'package:wero/core/providers/supabase_providers.dart';
import 'package:wero/models/emergency_contact.dart';
import 'package:wero/models/family_checkin.dart';
import 'package:wero/models/family_snapshot.dart';
import 'package:wero/screens/family/family_screen.dart';
import 'package:wero/screens/family/widgets/checkin_share_sheet.dart';
import 'package:wero/services/family_service.dart';
import 'package:wero/theme/app_theme.dart';

const owner = '11111111-1111-4111-8111-111111111111';
const contact = EmergencyContact(
  id: 'contact-fixture',
  userId: owner,
  name: 'Kerabat Simulasi',
  phoneNumber: '+6281234567890',
  relationship: 'Keluarga',
);
final savedCheckin = FamilyCheckin(
  id: 'checkin-fixture',
  userId: owner,
  userName: 'Warga Simulasi',
  status: 'SAFE',
  note: 'Catatan privat',
  latitude: -7.5,
  longitude: 110.4,
  createdAt: DateTime.parse('2026-12-13T02:00:00Z'),
);

class FixtureFamilyService extends FamilyService {
  FixtureFamilyService() : super(null);
  bool failFirstWrite = false;
  bool failContacts = false;
  bool cached = false;
  final ids = <String?>[];
  final positions = <double?>[];
  final checkins = <FamilyCheckin>[];

  @override
  Future<FamilySnapshot<EmergencyContact>> loadContacts(String userId) async {
    if (failContacts) throw const ServerException('Fixture unavailable');
    return FamilySnapshot(
      items: [contact],
      fromCache: cached,
      syncedAt: DateTime.parse('2026-12-12T01:00:00Z'),
    );
  }

  @override
  Future<FamilySnapshot<FamilyCheckin>> loadCheckins() async =>
      FamilySnapshot(items: checkins);
  @override
  Future<FamilyCheckin> submitCheckin({
    required String userId,
    required String userName,
    required String status,
    String? requestId,
    String? note,
    double? latitude,
    double? longitude,
    String? address,
  }) async {
    ids.add(requestId);
    positions.add(latitude);
    if (failFirstWrite) {
      failFirstWrite = false;
      throw const ServerException('Penyimpanan belum terkonfirmasi.');
    }
    final saved = FamilyCheckin(
      id: requestId!,
      userId: userId,
      userName: userName,
      status: status,
      note: note,
      latitude: latitude,
      longitude: longitude,
      createdAt: DateTime.parse('2026-12-13T02:00:00Z'),
    );
    checkins.add(saved);
    return saved;
  }
}

Future<void> pumpFamily(
  WidgetTester tester,
  FixtureFamilyService service, {
  Widget? screen,
  double width = 390,
  Future<bool> Function(Uri)? launcher,
}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => screen ?? const FamilyScreen(),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        supabaseClientProvider.overrideWithValue(null),
        currentUserProvider.overrideWithValue(
          User(
            id: owner,
            appMetadata: {},
            userMetadata: {},
            aud: 'authenticated',
            createdAt: '2026-12-13T00:00:00Z',
          ),
        ),
        familyServiceProvider.overrideWithValue(service),
        familyLinkLauncherProvider.overrideWithValue(
          launcher ?? (_) async => false,
        ),
      ],
      child: MaterialApp.router(
        theme: AppTheme.light,
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(width == 320 ? 1.25 : 1)),
          child: RepaintBoundary(
            key: const Key('family-preview-capture'),
            child: child!,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

String preview(WidgetTester tester) => tester
    .widget<SelectableText>(find.byKey(const Key('family-message-preview')))
    .data!;

Future<void> captureFamily(WidgetTester tester, String name) async {
  if (Platform.environment['WERO_FAMILY_PREVIEWS'] != '1') return;
  await tester.pumpAndSettle();
  await tester.runAsync(() async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const Key('family-preview-capture')),
    );
    final image = await boundary.toImage(pixelRatio: 1);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final folder = Directory('.temp/family-previews')
      ..createSync(recursive: true);
    File('${folder.path}/$name.png')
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
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final width in [320.0, 390.0]) {
    testWidgets(
      'family tabs and retry-to-preview flow work at ${width.toInt()}px without GPS',
      (tester) async {
        final service = FixtureFamilyService()..failFirstWrite = true;
        await pumpFamily(tester, service, width: width);
        expect(find.text('Tambah kerabat'), findsOneWidget);
        expect(find.text('Aman'), findsNothing);
        await captureFamily(tester, 'contacts-${width.toInt()}');
        await tester.tap(find.text('Check-in'));
        await tester.pumpAndSettle();
        expect(find.text('Tambah kerabat'), findsNothing);
        await tester.tap(find.text('Catat kondisi saya'));
        await tester.pumpAndSettle();
        expect(
          tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
          isFalse,
        );
        await tester.enterText(find.byType(TextField), 'Catatan privat');
        final save = find.text('Simpan dan pratinjau pesan');
        await tester.ensureVisible(save);
        await tester.tap(save);
        await tester.pumpAndSettle();
        expect(find.text('Penyimpanan belum terkonfirmasi.'), findsOneWidget);
        expect(service.checkins, isEmpty);
        await tester.ensureVisible(find.text('Coba simpan lagi'));
        await tester.tap(find.text('Coba simpan lagi'));
        await tester.pumpAndSettle();
        expect(find.byType(CheckinShareSheet), findsOneWidget);
        expect(service.ids.length, 2);
        expect(service.ids[0], service.ids[1]);
        expect(service.positions, [null, null]);
        expect(preview(tester), isNot(contains('Catatan privat')));
        expect(preview(tester), isNot(contains('mlat=')));
        await captureFamily(tester, 'share-${width.toInt()}');
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'preview requires explicit note, location and recipient choices before opening WhatsApp',
    (tester) async {
      final opened = <Uri>[];
      final service = FixtureFamilyService()..cached = true;
      await pumpFamily(
        tester,
        service,
        screen: Scaffold(body: CheckinShareSheet(checkin: savedCheckin)),
        launcher: (uri) async {
          opened.add(uri);
          return true;
        },
      );
      expect(opened, isEmpty);
      expect(preview(tester), isNot(contains('Catatan privat')));
      expect(preview(tester), isNot(contains('-7.5')));
      await tester.ensureVisible(find.text('Sertakan catatan'));
      await tester.tap(find.text('Sertakan catatan'));
      await tester.pumpAndSettle();
      expect(preview(tester), contains('Catatan privat'));
      await tester.ensureVisible(find.text('Sertakan lokasi saat check-in'));
      await tester.tap(find.text('Sertakan lokasi saat check-in'));
      await tester.pumpAndSettle();
      expect(preview(tester), contains('mlat=-7.5'));
      final dropdown = find.byType(DropdownButtonFormField<String>);
      await tester.ensureVisible(dropdown);
      await tester.tap(dropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kerabat Simulasi · +6281234567890').last);
      await tester.pumpAndSettle();
      final open = find.text('Buka WhatsApp');
      await tester.ensureVisible(open);
      await tester.tap(open);
      await tester.pumpAndSettle();
      expect(opened.length, 1);
      expect(opened.single.host, 'wa.me');
      expect(opened.single.queryParameters['text'], preview(tester));
      expect(
        find.textContaining(
          'Wero tidak dapat memastikan pesan sudah terkirim.',
        ),
        findsOneWidget,
      );
      expect(service.checkins, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'contact error still permits explicit copy without exposing note or location',
    (tester) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      final service = FixtureFamilyService()..failContacts = true;
      await pumpFamily(
        tester,
        service,
        screen: Scaffold(body: CheckinShareSheet(checkin: savedCheckin)),
      );
      expect(
        find.text(
          'Daftar kontak belum dapat dimuat. Anda tetap bisa menyalin pesan.',
        ),
        findsOneWidget,
      );
      final copy = find.text('Salin pesan');
      await tester.ensureVisible(copy);
      await tester.tap(copy);
      await tester.pumpAndSettle();
      expect(copied, contains('Kabar keselamatan Wero'));
      expect(copied, isNot(contains('Catatan privat')));
      expect(copied, isNot(contains('-7.5')));
      expect(
        find.text(
          'Pesan disalin. Pilih penerima dan kirim sendiri melalui aplikasi pesan.',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'failed WhatsApp launch offers explicit copy without claiming delivery',
    (tester) async {
      var clipboardWrites = 0;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') clipboardWrites++;
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await pumpFamily(
        tester,
        FixtureFamilyService(),
        screen: Scaffold(body: CheckinShareSheet(checkin: savedCheckin)),
      );
      final dropdown = find.byType(DropdownButtonFormField<String>);
      await tester.ensureVisible(dropdown);
      await tester.tap(dropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kerabat Simulasi · +6281234567890').last);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Buka WhatsApp'));
      await tester.tap(find.text('Buka WhatsApp'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'WhatsApp belum dapat dibuka. Gunakan Salin pesan untuk membagikan sendiri.',
        ),
        findsOneWidget,
      );
      expect(clipboardWrites, 0);
      expect(tester.takeException(), isNull);
    },
  );
}
