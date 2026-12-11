import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wero/services/magma_service.dart';
import 'package:wero/models/sos_event.dart';
import 'package:wero/models/bmkg_quake.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test('a network failure keeps the original timestamp and marks cached data stale', () async {
    final original = DateTime.utc(2026, 12, 10, 1);
    final payload = {
      'success': true,
      'data': [
        {'code': 'MRI'},
      ],
      'fetchedAt': original.toIso8601String(),
      'expiresAt': original.add(const Duration(minutes: 5)).toIso8601String(),
      'stale': false,
    };
    final online = MagmaService(
      client: MockClient((_) async => http.Response(jsonEncode(payload), 200)),
    );
    final first = await online.volcanoes();
    final offline = MagmaService(
      client: MockClient(
        (_) async => throw http.ClientException('offline'),
      ),
    );
    final cached = await offline.volcanoes();
    expect(first.fetchedAt, original);
    expect(cached.fetchedAt, original);
    expect(cached.offline, isTrue);
    expect(cached.stale, isTrue);
  });
  test('a failure with no cache does not invent an official report', () async {
    final service = MagmaService(
      client: MockClient((_) async => http.Response('{}', 503)),
    );
    await expectLater(service.volcanoes(), throwsA(anything));
  });
  test('SOS labels distinguish offer, acceptance and departure', () {
    SosEvent event(String claim) => SosEvent(
      id: 'case',
      victimId: 'resident',
      mode: 'PRIVATE',
      status: 'CLAIMED',
      responderStatuses: [claim],
      createdAt: DateTime.utc(2026),
    );
    expect(event('OFFERED').residentStatus, 'Menunggu jawaban tim');
    expect(event('ACCEPTED').residentStatus, 'Tim menerima tugas');
    expect(event('EN_ROUTE').residentStatus, 'Relawan sudah berangkat');
    expect(
      SosEvent.fromJson(event('ACCEPTED').toJson()).residentStatus,
      'Tim menerima tugas',
    );
  });
  test('negative tsunami text does not imply tsunami potential', () {
    final quake = BmkgQuake(
      tanggal: '2026-12-11',
      jam: '10:00',
      dateTime: DateTime.utc(2026, 12, 11),
      coordinates: '0,0',
      latitude: 0,
      longitude: 0,
      magnitude: 4.8,
      kedalaman: '10 km',
      wilayah: 'Contoh uji',
      potensi: 'Tidak berpotensi tsunami',
    );
    expect(quake.isTsunamiPotential, isFalse);
    expect(quake.severity, 'INFO');
  });
}
