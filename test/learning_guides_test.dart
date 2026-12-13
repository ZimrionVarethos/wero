import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:wero/core/providers/supabase_providers.dart';
import 'package:wero/data/geology_guides_data.dart';
import 'package:wero/models/emergency_guide.dart';
import 'package:wero/screens/guides/emergency_guide_detail_screen.dart';
import 'package:wero/services/offline_guide_service.dart';
import 'package:wero/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('offline Flutter geology material matches the shared web catalog', () {
    final catalog = jsonDecode(
      File('web/src/content/learning.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final lessons = catalog['lessons'] as List<dynamic>;
    expect(geologyEmergencyGuides.length, lessons.length);
    for (final guide in geologyEmergencyGuides) {
      final lesson = lessons.cast<Map<String, dynamic>>().firstWhere(
        (item) => item['id'] == guide.learningSlug,
      );
      expect(guide.title, lesson['title']);
      expect(guide.summary, lesson['summary']);
      expect(guide.reviewedAt, catalog['reviewedAt']);
      expect(guide.revision, catalog['version']);
      expect(
        guide.phases.map((phase) => phase.phaseName),
        (lesson['sections'] as List).map((item) => item['title']),
      );
      expect(
        guide.phases.expand((phase) => phase.instructions),
        (lesson['sections'] as List).expand((item) => item['bullets'] as List),
      );
      expect(
        guide.sources.map((source) => source.url),
        (lesson['sources'] as List).map((source) => source['url']),
      );
      expect(guide.emergencyNumbers, isEmpty);
    }
    const service = OfflineGuideService();
    expect(
      service.getGuides(category: GuideCategory.volcano).single.learningSlug,
      'gunung-api',
    );
    expect(
      service.getGuides(category: GuideCategory.landslide).single.learningSlug,
      'gerakan-tanah',
    );
    expect(
      service
          .getGuides(searchQuery: 'lahar')
          .any((guide) => guide.learningSlug == 'gunung-api'),
      isTrue,
    );
  });

  testWidgets(
    'small phone can read the volcano guide source and open the quiz entry',
    (tester) async {
      tester.view.physicalSize = const Size(320, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) =>
                EmergencyGuideDetailScreen(guide: geologyEmergencyGuides.first),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [supabaseClientProvider.overrideWithValue(null)],
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Sumber dan versi materi'),
        300,
      );
      await tester.scrollUntilVisible(
        find.text('Latihan pemahaman di web'),
        180,
      );
      expect(find.text('Latihan pemahaman di web'), findsOneWidget);
      expect(find.textContaining('Diperiksa editorial:'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
