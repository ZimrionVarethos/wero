import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:wero/screens/operations/widgets/sos_button.dart';

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wero/core/providers/auth_providers.dart';
import 'package:wero/core/providers/community_providers.dart';
import 'package:wero/core/providers/magma_providers.dart';
import 'package:wero/core/providers/operations_providers.dart';
import 'package:wero/core/providers/supabase_providers.dart';
import 'package:wero/models/magma_data.dart';
import 'package:wero/models/region.dart';
import 'package:wero/models/user_profile.dart';
import 'package:wero/screens/activity_screen.dart';
import 'package:wero/screens/onboarding_screen.dart';
import 'package:wero/screens/community/community_feed_screen.dart';
import 'package:wero/screens/explore_screen.dart';
import 'package:wero/screens/guides/emergency_guides_screen.dart';
import 'package:wero/screens/magma/magma_screen.dart';
import 'package:wero/screens/magma/magma_notifications_screen.dart';
import 'package:wero/screens/profile/profile_screen.dart';
import 'package:wero/screens/simulation/volcano_tour_screen.dart';
import 'package:wero/theme/app_theme.dart';

class _PreviewProfile extends UserProfileNotifier {
  @override
  Future<UserProfile?> build() async => const UserProfile(
    id: 'simulation-user',
    displayName: 'Warga Simulasi',
    regionId: 'simulation-region',
    regionName: 'Wilayah Simulasi',
  );
}

class _PreviewFeed extends CommunityFeedNotifier {
  @override
  CommunityFeedState build() => const CommunityFeedState();
  @override
  Future<void> loadInitial() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));
  final screens = <String, Widget>{
    'onboarding': const OnboardingScreen(),
    'home': const ActivityScreen(),
    'magma': const MagmaScreen(),
    'explore': const ExploreScreen(),
    'community': const CommunityFeedScreen(),
    'guides': const EmergencyGuidesScreen(),
    'profile': const ProfileScreen(),
    'inbox': const MagmaNotificationsScreen(),
    'tour': const VolcanoTourScreen(),
  };
  for (final width in [320.0, 390.0]) {
    for (final entry in screens.entries) {
      testWidgets(
        '${entry.key} keeps Atlas layout readable at ${width.toInt()}px',
        (tester) async {
          tester.view.physicalSize = Size(width, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final capture = GlobalKey();
          final router = GoRouter(
            routes: [
              GoRoute(path: '/', builder: (context, state) => entry.value),
            ],
          );
          addTearDown(router.dispose);
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                supabaseClientProvider.overrideWithValue(null),
                currentUserProvider.overrideWithValue(
                  User(
                    id: 'simulation-user',
                    email: 'simulation@example.test',
                    appMetadata: {},
                    userMetadata: {},
                    aud: 'authenticated',
                    createdAt: '2026-12-11T00:00:00Z',
                  ),
                ),
                userProfileProvider.overrideWith(_PreviewProfile.new),
                regionsListProvider.overrideWith(
                  (ref) async => [
                    const Region(
                      id: 'simulation-region',
                      name: 'Wilayah Simulasi',
                      level: 'CITY',
                    ),
                  ],
                ),
                recentLocalPostsProvider.overrideWith((ref) async => []),
                communityFeedProvider.overrideWith(_PreviewFeed.new),
                disasterEventsProvider.overrideWith((ref) async => []),
                magmaInboxProvider.overrideWith((ref) => Stream.value([])),
                magmaVolcanoesProvider.overrideWith(
                  (ref) async => MagmaData(
                    items: [
                      {
                        'code': 'SIM',
                        'name': 'Gunung Simulasi',
                        'province': 'Provinsi Simulasi',
                        'regency': 'Wilayah Simulasi',
                        'activityLevel': 2,
                        'activityLabel': 'Level II (Waspada)',
                        'statusSince': 'Data simulasi untuk uji tampilan',
                      },
                    ],
                    fetchedAt: DateTime.utc(2026, 12, 11),
                    expiresAt: DateTime.utc(2030),
                    stale: false,
                  ),
                ),
              ],
              child: RepaintBoundary(
                key: capture,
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
          await tester.pump();
          await tester.runAsync(() async {
            await GoogleFonts.pendingFonts();
          });
          await tester.pump(const Duration(milliseconds: 300));
          expect(tester.takeException(), isNull);
          if (entry.key == 'home') {
            final tileFinder = find.descendant(
              of: find.byType(SosButton),
              matching: find.byType(ListTile),
            );
            final tile = tester.widget<ListTile>(tileFinder);
            final tileContext = tester.element(tileFinder);
            final surface = tester.widget<Material>(
              find
                  .descendant(
                    of: find.byType(SosButton),
                    matching: find.byType(Material),
                  )
                  .first,
            );
            final background =
                tile.tileColor ??
                ListTileTheme.of(tileContext).tileColor ??
                surface.color!;
            final foreground = (tile.title! as Text).style!.color!;
            final a = background.computeLuminance(),
                b = foreground.computeLuminance();
            expect(
              (math.max(a, b) + .05) / (math.min(a, b) + .05),
              greaterThanOrEqualTo(4.5),
              reason: 'SOS text must stay readable after theme changes',
            );
          }
          if (Platform.environment['WERO_DESIGN_PREVIEWS'] == '1' &&
              width == 390) {
            await tester.runAsync(() async {
              final boundary =
                  capture.currentContext!.findRenderObject()!
                      as RenderRepaintBoundary;
              final image = await boundary.toImage(pixelRatio: 1.5);
              final bytes = await image.toByteData(
                format: ui.ImageByteFormat.png,
              );
              final directory = Directory('.temp/mobile-design')
                ..createSync(recursive: true);
              File('${directory.path}/${entry.key}.png')
                  .writeAsBytesSync(bytes!.buffer.asUint8List());
              image.dispose();
            });
          }
          if (entry.key == 'tour') {
            for (final stop in [1, 2, 3, 4]) {
              final chip = find.byType(ChoiceChip).at(stop);
              await Scrollable.ensureVisible(
                tester.element(chip),
                alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
              );
              await tester.tap(chip);
              await tester.pump(const Duration(milliseconds: 100));
              expect(tester.widget<ChoiceChip>(chip).selected, isTrue);
              if (Platform.environment['WERO_DESIGN_PREVIEWS'] == '1' &&
                  width == 390) {
                await tester.runAsync(() async {
                  final boundary =
                      capture.currentContext!.findRenderObject()!
                          as RenderRepaintBoundary;
                  final image = await boundary.toImage(pixelRatio: 1.5);
                  final bytes = await image.toByteData(
                    format: ui.ImageByteFormat.png,
                  );
                  File('.temp/mobile-design/tour-stop-$stop.png')
                      .writeAsBytesSync(bytes!.buffer.asUint8List());
                  image.dispose();
                });
              }
            }
            await tester.scrollUntilVisible(
              find.text('Ilustrasi untuk belajar'),
              250,
              scrollable: find
                  .byWidgetPredicate(
                    (w) =>
                        w is Scrollable &&
                        w.axisDirection == AxisDirection.down,
                  )
                  .first,
            );
            expect(tester.takeException(), isNull);
          }
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump();
        },
      );
    }
  }
}
