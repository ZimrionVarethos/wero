import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wero/core/providers/mitigation_video_providers.dart';
import 'package:wero/core/providers/supabase_providers.dart';
import 'package:wero/models/mitigation_video.dart';
import 'package:wero/screens/learning/mitigation_video_screen.dart';
import 'package:wero/services/mitigation_video_service.dart';
import 'package:wero/theme/app_theme.dart';

void main() {
  test('video service treats missing configuration as empty and rejects unsafe IDs', () async {
    for (final entry in [
      {'success': true, 'video': null},
      {
        'success': true,
        'video': {'id': 'M7lc1UVf-VE'},
      },
    ]) {
      final service = MitigationVideoService(
        client: MockClient((request) async {
          expect(request.method, 'GET');
          expect(request.url.path, '/api/mobile/video');
          return http.Response(jsonEncode(entry), 200);
        }),
      );
      final video = await service.fetch();
      expect(video?.id, entry['video'] == null ? null : 'M7lc1UVf-VE');
      if (video != null) {
        expect(
          video.watchUri.toString(),
          'https://www.youtube.com/watch?v=M7lc1UVf-VE',
        );
      }
    }
    for (final id in [
      'javascript:alert(1)',
      'https://evil.test',
      'short',
      'M7lc1UVf-VE/extra',
      42,
    ]) {
      expect(MitigationVideo.fromJson({'id': id}), isNull);
    }
    for (final response in [
      http.Response('{}', 503),
      http.Response('not json', 200),
      http.Response('{"success":false}', 200),
      http.Response('{"success":true,"video":{"id":"unsafe"}}', 200),
    ]) {
      final service = MitigationVideoService(
        client: MockClient((_) async => response),
      );
      await expectLater(service.fetch(), throwsA(isA<Exception>()));
    }
  });

  testWidgets(
    'video loads only after tap and keeps guide navigation available',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var playerBuilds = 0;
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => MitigationVideoScreen(
              playerBuilder: (video) {
                playerBuilds++;
                return const AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Center(child: Text('Player SIMULASI')),
                );
              },
            ),
          ),
          GoRoute(
            path: '/belajar/gunung-api',
            builder: (_, _) => const Scaffold(body: Text('Panduan SIMULASI')),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            supabaseClientProvider.overrideWithValue(null),
            mitigationVideoProvider.overrideWith(
              (ref) async => MitigationVideo.fromJson({'id': 'M7lc1UVf-VE'}),
            ),
          ],
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: router,
          ),
        ),
      );
      await tester.pump();
      await tester.runAsync(() async => GoogleFonts.pendingFonts());
      await tester.pumpAndSettle();
      expect(playerBuilds, 0);
      await tester.ensureVisible(find.text('Muat video YouTube'));
      await tester.tap(find.text('Muat video YouTube'));
      await tester.pump();
      expect(playerBuilds, 1);
      expect(find.text('Player SIMULASI'), findsOneWidget);
      await tester.ensureVisible(find.text('Lanjut belajar tanpa video'));
      await tester.tap(find.text('Lanjut belajar tanpa video'));
      await tester.pumpAndSettle();
      expect(find.text('Panduan SIMULASI'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'offline video offers retry and empty configuration shows a useful fallback',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var calls = 0;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            supabaseClientProvider.overrideWithValue(null),
            mitigationVideoProvider.overrideWith((ref) async {
              if (++calls == 1) throw Exception('SIMULASI offline');
              return null;
            }),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const MitigationVideoScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.runAsync(() async => GoogleFonts.pendingFonts());
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Video belum dapat dimuat'),
        200,
      );
      expect(find.text('Video belum dapat dimuat'), findsOneWidget);
      await tester.ensureVisible(find.text('Coba lagi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Coba lagi'));
      await tester.pumpAndSettle();
      expect(find.text('Video mitigasi segera hadir'), findsOneWidget);
      expect(find.text('Muat video YouTube'), findsNothing);
      expect(calls, 2);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
