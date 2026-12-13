import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wero/core/config/app_config.dart';
import 'package:wero/core/providers/auth_providers.dart';
import 'package:wero/core/providers/supabase_providers.dart';
import 'package:wero/core/providers/web_demo_providers.dart';
import 'package:wero/routing/auth_redirect.dart';
import 'package:wero/screens/auth/widgets/login_form_card.dart';
import 'package:wero/services/auth_service.dart';
import 'package:wero/services/web_demo_login_service.dart';
import 'package:wero/theme/app_theme.dart';

const credentials = WebDemoCredentials(
  email: 'demo@example.test',
  password: 'simulation-only-password',
);

class _AuthSpy extends AuthService {
  _AuthSpy() : super(null);
  int calls = 0;
  String? email;
  String? password;
  @override
  Future<AuthResponse?> signIn({
    required String email,
    required String password,
  }) async {
    calls++;
    this.email = email;
    this.password = password;
    return AuthResponse();
  }
}

Future<void> _form(
  WidgetTester tester,
  Completer<WebDemoCredentials?> response,
  _AuthSpy auth, {
  bool enabled = true,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        hostedWebDemoProvider.overrideWithValue(enabled),
        webDemoCredentialsProvider.overrideWith((ref) => response.future),
        supabaseClientProvider.overrideWithValue(null),
        authServiceProvider.overrideWithValue(auth),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: SingleChildScrollView(
            padding: EdgeInsets.all(24),
            child: LoginFormCard(),
          ),
        ),
      ),
    ),
  );
  await tester.runAsync(() async {
    await GoogleFonts.pendingFonts();
  });
  await tester.pump();
}

String field(WidgetTester tester, int index) => tester
    .widget<TextFormField>(find.byType(TextFormField).at(index))
    .controller!
    .text;

void main() {
  test('autofill is limited to an explicitly marked hosted web demo, without changing login guards', () {
    for (final isWeb in [false, true]) {
      for (final url in [
        'https://wero.example/app/index.html?demo=1#/',
        'https://wero.example/app/index.html#/',
        'https://wero.example/other?demo=1',
        'file:///app/index.html?demo=1',
      ]) {
        expect(
          AppConfig.resolveHostedWebDemo(isWeb: isWeb, pageUri: Uri.parse(url)),
          isWeb && url.startsWith('https://wero.example/app/index.html?demo=1'),
        );
      }
    }
    expect(
      authenticationRedirect(
        isAuthenticated: false,
        location: Uri.parse('/activity?demo=1'),
      ),
      startsWith('/login'),
    );
  });

  test('disabled demo never fetches credentials; valid runtime data is parsed and failures return unavailable', () async {
    var requests = 0;
    final client = MockClient((request) async {
      requests++;
      expect(
        request.url.toString(),
        'https://wero.example/api/demo/credentials',
      );
      return http.Response(
        jsonEncode({
          'success': true,
          'credentials': {
            'email': credentials.email,
            'password': credentials.password,
          },
        }),
        200,
      );
    });
    const service = WebDemoLoginService();
    expect(
      await service.fetch(
        enabled: false,
        backendUrl: 'https://wero.example',
        client: client,
      ),
      isNull,
    );
    expect(requests, 0);
    final result = await service.fetch(
      enabled: true,
      backendUrl: 'https://wero.example',
      client: client,
    );
    expect(result?.email, credentials.email);
    expect(result?.password, credentials.password);
    for (final response in [
      http.Response('{}', 503),
      http.Response('{bad', 200),
      http.Response('{"success":true,"credentials":{"password":123}}', 200),
    ]) {
      expect(
        await service.fetch(
          enabled: true,
          backendUrl: 'https://wero.example',
          client: MockClient((_) async => response),
        ),
        isNull,
      );
    }
  });

  testWidgets(
    'demo fills both fields without automatic login and submits through the normal auth service',
    (tester) async {
      final response = Completer<WebDemoCredentials?>();
      final auth = _AuthSpy();
      await _form(tester, response, auth);
      response.complete(credentials);
      await tester.pump();
      await tester.pump();
      expect(field(tester, 0), credentials.email);
      expect(field(tester, 1), credentials.password);
      expect(auth.calls, 0);
      expect(find.text('Belum punya akun? Daftar'), findsNothing);
      await tester.ensureVisible(find.text('Masuk ke Wero'));
      await tester.tap(find.text('Masuk ke Wero'));
      await tester.pump();
      await tester.pump();
      expect(auth.calls, 1);
      expect(auth.email, credentials.email);
      expect(auth.password, credentials.password);
      expect(
        find.text('Sesi belum terbentuk. Silakan masuk kembali.'),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('late demo responses cannot overwrite typing or opting out', (
    tester,
  ) async {
    final response = Completer<WebDemoCredentials?>();
    await _form(tester, response, _AuthSpy());
    await tester.enterText(
      find.byType(TextFormField).first,
      'own@example.test',
    );
    response.complete(credentials);
    await tester.pump();
    await tester.pump();
    expect(field(tester, 0), 'own@example.test');
    expect(field(tester, 1), isEmpty);
    await tester.ensureVisible(find.text('Gunakan akun sendiri'));
    await tester.tap(find.text('Gunakan akun sendiri'));
    await tester.pump();
    expect(field(tester, 0), 'own@example.test');
    expect(find.text('Belum punya akun? Daftar'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    final late = Completer<WebDemoCredentials?>();
    await _form(tester, late, _AuthSpy());
    await tester.tap(find.text('Gunakan akun sendiri'));
    await tester.pump();
    late.complete(credentials);
    await tester.pump();
    await tester.pump();
    expect(field(tester, 0), isEmpty);
    expect(field(tester, 1), isEmpty);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'native and ordinary login stay unfilled; a demo account can be cleared for personal login',
    (tester) async {
      final disabled = Completer<WebDemoCredentials?>();
      await _form(tester, disabled, _AuthSpy(), enabled: false);
      disabled.complete(credentials);
      await tester.pump();
      await tester.pump();
      expect(field(tester, 0), isEmpty);
      expect(field(tester, 1), isEmpty);
      expect(find.text('Gunakan akun sendiri'), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      final enabled = Completer<WebDemoCredentials?>();
      await _form(tester, enabled, _AuthSpy());
      enabled.complete(credentials);
      await tester.pump();
      await tester.pump();
      await tester.tap(find.text('Gunakan akun sendiri'));
      await tester.pump();
      expect(field(tester, 0), isEmpty);
      expect(field(tester, 1), isEmpty);
      expect(find.text('Belum punya akun? Daftar'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
