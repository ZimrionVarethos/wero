import 'package:shared_preferences/shared_preferences.dart';
import 'package:wero/services/family_service.dart';
import 'package:wero/services/community_cache_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wero/models/disaster_event.dart';
import 'package:wero/models/user_profile.dart';
import 'package:wero/models/bmkg_quake.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test('signed out family data does not fall back to sample or previous-account records', () async {
    final service = FamilyService(null);
    expect(await service.fetchContacts('guest_user'), isEmpty);
    expect(await service.fetchRecentCheckins(), isEmpty);
    await expectLater(
      service.submitCheckin(
        userId: 'guest_user',
        userName: 'Simulasi',
        status: 'SAFE',
      ),
      throwsA(anything),
    );
  });
  test('community offline caches are isolated between accounts', () async {
    const first = CommunityCacheService(userId: 'account-a');
    const second = CommunityCacheService(userId: 'account-b');
    await first.savePosts(scope: 'NATIONAL', posts: []);
    expect(await first.getLastUpdated(scope: 'NATIONAL'), isNotNull);
    expect(await second.getLastUpdated(scope: 'NATIONAL'), isNull);
  });
  DisasterEvent event({
    List<String> ids = const [],
    List<String> names = const [],
  }) => DisasterEvent(
    id: 'fixture',
    source: 'Petugas',
    sourceEventId: 'MANUAL-fixture',
    disasterType: 'OTHER',
    severity: 'AWAS',
    headline: 'Simulasi uji',
    targetType: 'SPECIFIC',
    targetRegionIds: ids,
    targetRegions: names,
  );
  const profile = UserProfile(
    id: 'resident',
    displayName: 'Simulasi',
    regionId: 'city-a',
    regionName: 'Kota Bogor',
  );
  test('a specific broadcast with no target never triggers an alert', () {
    expect(event().isTargetedFor(profile), isFalse);
  });
  test('region identifiers take precedence over similar place names', () {
    expect(
      event(ids: ['city-b'], names: ['Kota Bogor']).isTargetedFor(profile),
      isFalse,
    );
    expect(event(names: ['Kabupaten Bogor']).isTargetedFor(profile), isFalse);
    expect(event(ids: ['city-a']).isTargetedFor(profile), isTrue);
  });
  test(
    'an invalid earthquake cannot acquire a fabricated current timestamp',
    () {
      expect(
        () => BmkgQuake.fromJson({
          'Coordinates': '-7.5,110.4',
          'Magnitude': '5.0',
        }),
        throwsFormatException,
      );
      expect(
        () => BmkgQuake.fromJson({
          'Coordinates': 'NaN,110.4',
          'Magnitude': '5.0',
          'DateTime': '2026-12-11T00:00:00Z',
        }),
        throwsFormatException,
      );
    },
  );
  test('a cached earthquake round trip retains one valid shakemap URL', () {
    final first = BmkgQuake.fromJson({
      'Coordinates': '-7.5,110.4',
      'Magnitude': '5.0',
      'DateTime': '2026-12-11T00:00:00Z',
      'Shakemap': 'fixture.jpg',
    });
    final cached = BmkgQuake.fromJson(first.toJson());
    expect(cached.dateTime, first.dateTime);
    expect(
      cached.shakemapUrl,
      'https://data.bmkg.go.id/DataMKG/TEWS/fixture.jpg',
    );
  });
}
