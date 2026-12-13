import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wero/core/providers/supabase_providers.dart';
import 'package:wero/routing/app_router.dart';
import 'package:wero/routing/auth_redirect.dart';
import 'package:wero/screens/auth/login_screen.dart';
import 'package:wero/screens/learning/mitigation_video_screen.dart';
import 'package:wero/core/providers/mitigation_video_providers.dart';
import 'package:wero/theme/app_theme.dart';

final user = User(
  id: 'simulation-user',
  appMetadata: {},
  userMetadata: {},
  aud: 'authenticated',
  createdAt: '2026-12-13T00:00:00Z',
);

class _Session extends Notifier<User?> {
  @override
  User? build() => null;
  void signIn() => state = user;
  void signOut() => state = null;
}

final sessionProvider = NotifierProvider<_Session, User?>(_Session.new);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final font = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await font.load();
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('all app destinations require login, including formerly public home and map', () {
    for (final path in [
      '/activity',
      '/statistics',
      '/explore',
      '/community',
      '/community/create',
      '/profile',
      '/evacuation',
      '/guides',
      '/assistant',
      '/family',
      '/moderation',
      '/bmkg-quakes',
      '/volcano-tour',
      '/video-mitigasi',
      '/magma',
      '/magma/MER?publication=simulation-publication',
      '/magma-notifications',
      '/volunteer-tasks',
      '/belajar/gunung-api',
      '/belajar/gempa-bumi',
      '/belajar/tsunami',
      '/belajar/gerakan-tanah',
      '/onboarding/region',
    ]) {
      final destination = Uri.parse(path);
      final redirect = Uri.parse(
        authenticationRedirect(isAuthenticated: false, location: destination)!,
      );
      expect(redirect.path, '/login', reason: path);
      expect(redirect.queryParameters['next'], path, reason: path);
    }
    for (final path in ['/', '/login']) {
      expect(
        authenticationRedirect(
          isAuthenticated: false,
          location: Uri.parse(path),
        ),
        isNull,
      );
    }
  });

  test(
    'publication identity survives login and external return URLs are rejected',
    () {
      const destination = '/magma/MER?publication=version-123';
      final login = authenticationRedirect(
        isAuthenticated: false,
        location: Uri.parse(destination),
      )!;
      expect(
        authenticationRedirect(
          isAuthenticated: true,
          location: Uri.parse(login),
        ),
        destination,
      );
      for (final value in [
        'https://evil.example/path',
        '//evil.example/path',
        '/\\evil.example',
        'javascript:alert(1)',
        '/login?next=/login',
        '/unknown',
        '/activity#fragment',
      ]) {
        expect(safeReturnLocation(value), isNull, reason: value);
      }
      expect(safeReturnLocation('/guides/detail'), '/guides');
      expect(safeReturnLocation('/community/detail'), '/community');
    },
  );

  testWidgets(
    'opening, deep link, sign-in and sign-out use the real router guard',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final container = ProviderContainer(
        overrides: [
          supabaseClientProvider.overrideWithValue(null),
          mitigationVideoProvider.overrideWith((ref) async => null),
          currentUserProvider.overrideWith((ref) => ref.watch(sessionProvider)),
        ],
      );
      addTearDown(container.dispose);
      final router = container.read(routerProvider);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: Consumer(
            builder: (context, ref, _) => MaterialApp.router(
              theme: AppTheme.light,
              routerConfig: ref.watch(routerProvider),
              debugShowCheckedModeBanner: false,
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('Mulai'));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byType(LoginScreen), findsOneWidget);
      router.go('/volcano-tour');
      await tester.pump(const Duration(milliseconds: 400));
      expect(router.routerDelegate.currentConfiguration.uri.path, '/login');
      expect(
        router.routerDelegate.currentConfiguration.uri.queryParameters['next'],
        '/volcano-tour',
      );
      container.read(sessionProvider.notifier).signIn();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        '/video-mitigasi',
      );
      expect(find.byType(MitigationVideoScreen), findsOneWidget);
      container.read(sessionProvider.notifier).signOut();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();
      expect(router.routerDelegate.currentConfiguration.uri.path, '/login');
      expect(find.byType(MitigationVideoScreen), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  for (final width in [320.0, 390.0]) {
    testWidgets('login and registration stay readable at ${width.toInt()}px', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final key = GlobalKey();
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (context, state) => const LoginScreen()),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [supabaseClientProvider.overrideWithValue(null)],
          child: RepaintBoundary(
            key: key,
            child: MaterialApp.router(
              theme: AppTheme.light,
              routerConfig: router,
              debugShowCheckedModeBanner: false,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(width == 320 ? 1.35 : 1),
                ),
                child: child!,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.runAsync(() async {
        await GoogleFonts.pendingFonts();
      });
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Kembali ke Beranda'), findsNothing);
      expect(tester.takeException(), isNull);
      if (Platform.environment['WERO_DESIGN_PREVIEWS'] == '1') {
        await tester.runAsync(() async {
          final image =
              await (key.currentContext!.findRenderObject()!
                      as RenderRepaintBoundary)
                  .toImage(pixelRatio: 1.5);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          Directory('.temp/mobile-auth-preview').createSync(recursive: true);
          File('.temp/mobile-auth-preview/login-${width.toInt()}.png')
              .writeAsBytesSync(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }
      await tester.ensureVisible(find.text('Belum punya akun? Daftar'));
      await tester.tap(find.text('Belum punya akun? Daftar'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Nama lengkap'), findsOneWidget);
      await tester.ensureVisible(find.text('Buat akun'));
      await tester.tap(find.text('Buat akun'));
      await tester.pump();
      expect(find.text('Isi nama lengkapmu.'), findsOneWidget);
      expect(tester.takeException(), isNull);
      tester.view.physicalSize = Size(width, 500);
      await tester.pump();
      await tester.ensureVisible(find.text('Kata sandi'));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
