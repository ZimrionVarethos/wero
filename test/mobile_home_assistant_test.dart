import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wero/core/providers/ai_assistant_providers.dart';
import 'package:wero/core/providers/operations_providers.dart';
import 'package:wero/core/providers/supabase_providers.dart';
import 'package:wero/models/chat_message.dart';
import 'package:wero/models/sos_event.dart';
import 'package:wero/screens/assistant/assistant_screen.dart';
import 'package:wero/screens/assistant/widgets/chat_action_pills.dart';
import 'package:wero/screens/operations/widgets/sos_dialog.dart';
import 'package:wero/services/ai_assistant_service.dart';
import 'package:wero/theme/app_theme.dart';
import 'package:wero/widgets/app_header.dart';

final user = User(
  id: 'simulation-user',
  appMetadata: {},
  userMetadata: {},
  aud: 'authenticated',
  createdAt: '2026-12-13T00:00:00Z',
);

class _SosState extends ActiveSosNotifier {
  _SosState(this.value);
  final SosEvent? value;
  int sends = 0;
  @override
  Future<SosEvent?> build() async => value;
  @override
  Future<SosEvent> triggerSos({
    required String mode,
    required double latitude,
    required double longitude,
    double accuracyM = 10,
    String? note,
  }) async {
    sends++;
    throw StateError('Unexpected send in presentation test');
  }
}

class _Assistant extends AiAssistantService {
  _Assistant(this.result);
  final Completer<ChatMessage> result;
  final queries = <String>[];
  @override
  Future<ChatMessage> generateResponse(
    String userQuery, {
    List<ChatMessage> previousMessages = const [],
    bool forceOffline = false,
  }) {
    queries.add(userQuery);
    return result.future;
  }
}

Future<void> ready(WidgetTester tester) async {
  await tester.pump();
  await tester.runAsync(() async {
    await GoogleFonts.pendingFonts();
  });
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  testWidgets(
    'header SOS opens confirmation without sending and stays beside history',
    (tester) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final sos = _SosState(null);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            supabaseClientProvider.overrideWithValue(null),
            currentUserProvider.overrideWithValue(user),
            activeSosProvider.overrideWith(() => sos),
            disasterEventsProvider.overrideWith((ref) async => []),
          ],
          child: MaterialApp(
            theme: AppTheme.light.copyWith(platform: TargetPlatform.windows),
            home: const Scaffold(appBar: AppHeader(showBackButton: false)),
          ),
        ),
      );
      await ready(tester);
      final action = find.byTooltip('SOS · Bantuan darurat');
      expect(tester.getSize(action).shortestSide, greaterThanOrEqualTo(44));
      expect(
        tester.getCenter(action).dy,
        closeTo(tester.getCenter(find.byTooltip('Riwayat & Peringatan')).dy, 1),
      );
      await tester.tap(action);
      await tester.pumpAndSettle();
      expect(find.byType(SosConfirmationDialog), findsOneWidget);
      expect(sos.sends, 0);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('existing SOS opens its server status instead of a new request', (
    tester,
  ) async {
    final sos = _SosState(
      SosEvent(
        id: 'simulation-sos',
        victimId: user.id,
        mode: 'PRIVATE',
        status: 'ACTIVE',
        createdAt: DateTime.utc(2026, 12, 13),
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          supabaseClientProvider.overrideWithValue(null),
          currentUserProvider.overrideWithValue(user),
          activeSosProvider.overrideWith(() => sos),
          disasterEventsProvider.overrideWith((ref) async => []),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: const Scaffold(appBar: AppHeader(showBackButton: false)),
        ),
      ),
    );
    await ready(tester);
    await tester.tap(find.byTooltip('SOS · Lihat status bantuan'));
    await tester.pumpAndSettle();
    expect(find.text('Bantuan saya'), findsOneWidget);
    expect(find.text('Tercatat di posko'), findsOneWidget);
    expect(find.byType(SosConfirmationDialog), findsNothing);
    expect(sos.sends, 0);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  for (final width in [320.0, 390.0]) {
    testWidgets(
      'assistant sends once and remains usable with keyboard at ${width.toInt()}px',
      (tester) async {
        tester.view.physicalSize = Size(width, 700);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetViewInsets);
        final response = Completer<ChatMessage>();
        final assistant = _Assistant(response);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              supabaseClientProvider.overrideWithValue(null),
              currentUserProvider.overrideWithValue(user),
              activeSosProvider.overrideWith(() => _SosState(null)),
              disasterEventsProvider.overrideWith((ref) async => []),
              aiAssistantServiceProvider.overrideWithValue(assistant),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  disableAnimations: true,
                  textScaler: TextScaler.linear(width == 320 ? 1.35 : 1),
                ),
                child: child!,
              ),
              home: const AssistantScreen(),
            ),
          ),
        );
        await ready(tester);
        expect(tester.takeException(), isNull);
        tester.view.viewInsets = const FakeViewPadding(bottom: 260);
        await tester.pump();
        await tester.enterText(find.byType(TextField), 'Pertanyaan SIMULASI');
        await tester.tap(find.byTooltip('Kirim pesan'));
        await tester.pump();
        expect(assistant.queries, ['Pertanyaan SIMULASI']);
        expect(
          tester
              .widget<IconButton>(
                find.widgetWithIcon(IconButton, Icons.arrow_upward_rounded),
              )
              .onPressed,
          isNull,
        );
        expect(tester.takeException(), isNull);
        response.complete(
          ChatMessage(
            id: 'simulation-reply',
            role: ChatRole.assistant,
            text: 'Jawaban SIMULASI.',
            timestamp: DateTime.utc(2026, 12, 13),
            isOfflineFallback: true,
          ),
        );
        await tester.pump();
        await tester.pump();
        expect(
          find.text('Jawaban SIMULASI.', findRichText: true),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  testWidgets(
    'chat actions preserve map navigation and require confirmation before a phone call',
    (tester) async {
      const actions = [
        ChatAction(label: 'Peta Bantuan', route: '/evacuation'),
        ChatAction(label: 'Nomor Darurat', phoneNumber: '112'),
      ];
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const Scaffold(
              body: Center(
                child: SizedBox(
                  width: 280,
                  child: ChatActionPills(actions: actions),
                ),
              ),
            ),
          ),
          GoRoute(
            path: '/evacuation',
            builder: (_, _) => const Scaffold(body: Text('Peta SIMULASI')),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      );
      await ready(tester);
      await tester.tap(find.text('Peta Bantuan'));
      await tester.pumpAndSettle();
      expect(find.text('Peta SIMULASI'), findsOneWidget);
      router.go('/');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nomor Darurat'));
      await tester.pumpAndSettle();
      expect(find.text('Hubungi nomor resmi 112?'), findsOneWidget);
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(find.text('Panggilan Darurat'), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
