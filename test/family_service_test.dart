import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wero/core/errors/app_exceptions.dart';
import 'package:wero/models/family_checkin.dart';
import 'package:wero/services/family_service.dart';
import 'package:wero/utils/family_sharing.dart';

const ownerId = '11111111-1111-4111-8111-111111111111';
const otherId = '22222222-2222-4222-8222-222222222222';

class FamilyFixture {
  late final SupabaseClient client;
  final contacts = <Map<String, dynamic>>[];
  final checkins = <Map<String, dynamic>>[];
  final requests = <http.Request>[];
  bool offline = false;
  bool deny = false;
  bool loseWriteResponse = false;

  Future<void> start() async {
    final jwt =
        '${base64Url.encode(utf8.encode('{"alg":"HS256"}'))}.${base64Url.encode(utf8.encode('{"sub":"$ownerId","exp":2100000000}'))}.fixture';
    client = SupabaseClient(
      'https://fixture.example',
      'public-fixture',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient((request) async {
        requests.add(request);
        final headers = {'content-type': 'application/json'};
        if (request.url.path.contains('/auth/')) {
          return http.Response(
            jsonEncode({
              'access_token': jwt,
              'refresh_token': 'fixture-refresh',
              'expires_in': 3600,
              'token_type': 'bearer',
              'user': {
                'id': ownerId,
                'aud': 'authenticated',
                'role': 'authenticated',
                'email': 'simulation@example.test',
                'app_metadata': {},
                'user_metadata': {},
                'created_at': '2026-12-13T00:00:00Z',
              },
            }),
            200,
            headers: headers,
            request: request,
          );
        }
        if (offline) throw http.ClientException('Fixture network unavailable');
        if (deny) {
          return http.Response(
            jsonEncode({'message': 'Fixture denied', 'code': '42501'}),
            403,
            headers: headers,
            request: request,
          );
        }
        final rows = request.url.path.endsWith('emergency_contacts')
            ? contacts
            : checkins;
        if (request.method == 'POST') {
          final body = Map<String, dynamic>.from(
            jsonDecode(request.body) as Map,
          );
          final id = body['id'] ?? '33333333-3333-4333-8333-333333333333';
          if (rows.any((row) => row['id'] == id)) {
            return http.Response('[]', 201, headers: headers, request: request);
          }
          final row = {...body, 'id': id, 'created_at': '2026-12-13T02:00:00Z'};
          rows.insert(0, row);
          if (loseWriteResponse) {
            loseWriteResponse = false;
            throw http.ClientException('Fixture response lost after insert');
          }
          final single =
              request.headers['Accept']?.contains('vnd.pgrst.object') ??
              request.headers['accept']?.contains('vnd.pgrst.object') ??
              false;
          return http.Response(
            jsonEncode(single ? row : [row]),
            201,
            headers: headers,
            request: request,
          );
        }
        final matches = rows
            .where(
              (row) => request.url.queryParameters.entries.every(
                (entry) =>
                    !entry.value.startsWith('eq.') ||
                    row[entry.key] == entry.value.substring(3),
              ),
            )
            .toList();
        if (request.method == 'PATCH') {
          final update = Map<String, dynamic>.from(
            jsonDecode(request.body) as Map,
          );
          for (final row in matches) {
            row.addAll(update);
          }
        }
        if (request.method == 'DELETE') {
          rows.removeWhere((row) => matches.contains(row));
        }
        final single =
            request.headers['Accept']?.contains('vnd.pgrst.object') ??
            request.headers['accept']?.contains('vnd.pgrst.object') ??
            false;
        return http.Response(
          jsonEncode(single ? matches.single : matches),
          200,
          headers: headers,
          request: request,
        );
      }),
    );
    await client.auth.setSession('fixture-refresh');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('phone normalization rejects injection and supports Indonesian and international numbers', () {
    expect(normalizeFamilyPhone('0812-3456-7890'), '+6281234567890');
    expect(normalizeFamilyPhone('+44 (20) 7946-0958'), '+442079460958');
    expect(normalizeFamilyPhone('006281234567890'), '+6281234567890');
    for (final input in [
      '+62hello81234',
      'javascript:alert(1)',
      '+62+81234',
      '123',
      '0000000000000000000',
    ]) {
      expect(normalizeFamilyPhone(input), isNull);
    }
  });

  final checkin = FamilyCheckin(
    id: 'fixture',
    userId: ownerId,
    userName: 'Warga Simulasi',
    status: 'SAFE',
    note: 'Catatan privat',
    latitude: -7.5,
    longitude: 110.4,
    address: 'Alamat privat',
    createdAt: DateTime.parse('2026-12-13T02:00:00Z'),
  );
  test('share preview excludes note and location until explicitly selected and preserves record time', () {
    final message = familyShareMessage(checkin);
    expect(message, contains('13-12-2026 09:00 WIB'));
    expect(message, isNot(contains('Catatan privat')));
    expect(message, isNot(contains('Alamat privat')));
    expect(message, isNot(contains('-7.5')));
    final selected = familyShareMessage(
      checkin,
      includeNote: true,
      includeLocation: true,
    );
    expect(selected, contains('Catatan privat'));
    expect(selected, contains('openstreetmap.org/?mlat=-7.5'));
    final uri = familyWhatsAppUri('081234567890', selected);
    expect(uri.host, 'wa.me');
    expect(uri.path, '/6281234567890');
    expect(uri.queryParameters['text'], selected);
    expect(
      () => FamilyCheckin.fromJson({'id': 'fixture', 'created_at': 'invalid'}),
      throwsFormatException,
    );
  });

  test('contacts use private owner filters and offline snapshots retain original sync time', () async {
    final fixture = FamilyFixture();
    await fixture.start();
    addTearDown(fixture.client.dispose);
    final service = FamilyService(fixture.client);
    final contact = await service.addContact(
      userId: ownerId,
      name: 'Kerabat Simulasi',
      phoneNumber: '081234567890',
      relationship: 'Keluarga',
    );
    expect(contact.phoneNumber, '+6281234567890');
    final online = await service.loadContacts(ownerId);
    expect(online.items.length, 1);
    expect(online.fromCache, isFalse);
    fixture.offline = true;
    final cached = await service.loadContacts(ownerId);
    expect(cached.fromCache, isTrue);
    expect(cached.syncedAt, online.syncedAt);
    expect(cached.items.single.name, contact.name);
    expect(
      fixture.requests
          .where(
            (request) =>
                request.method == 'GET' &&
                request.url.path.endsWith('emergency_contacts'),
          )
          .every(
            (request) =>
                request.url.queryParameters['user_id'] == 'eq.$ownerId',
          ),
      isTrue,
    );
    await expectLater(
      service.loadContacts(otherId),
      throwsA(isA<AppAuthException>()),
    );
  });

  test('server failures with no cache show errors and permission failures do not look like empty data', () async {
    final fixture = FamilyFixture();
    await fixture.start();
    addTearDown(fixture.client.dispose);
    final service = FamilyService(fixture.client);
    fixture.offline = true;
    await expectLater(service.loadCheckins(), throwsA(isA<ServerException>()));
    fixture.offline = false;
    await service.loadCheckins();
    fixture.deny = true;
    await expectLater(
      service.loadCheckins(),
      throwsA(isA<PermissionDeniedException>()),
    );
  });

  test('retry after an uncertain check-in response uses the same row without overwriting the saved payload', () async {
    final fixture = FamilyFixture();
    await fixture.start();
    addTearDown(fixture.client.dispose);
    final service = FamilyService(fixture.client);
    fixture.loseWriteResponse = true;
    const id = '44444444-4444-4444-8444-444444444444';
    await expectLater(
      service.submitCheckin(
        requestId: id,
        userId: ownerId,
        userName: 'Warga Simulasi',
        status: 'SAFE',
      ),
      throwsA(isA<ServerException>()),
    );
    final saved = await service.submitCheckin(
      requestId: id,
      userId: ownerId,
      userName: 'Warga Simulasi',
      status: 'EVACUATING',
    );
    expect(saved.status, 'SAFE');
    expect(saved.id, id);
    expect(fixture.checkins.length, 1);
    expect(fixture.checkins.single['latitude'], isNull);
    expect(
      fixture.requests
          .where(
            (request) =>
                request.method == 'POST' &&
                request.url.path.endsWith('family_checkins'),
          )
          .every(
            (request) =>
                request.headers['Prefer']?.contains('ignore-duplicates') ??
                request.headers['prefer']?.contains('ignore-duplicates') ??
                false,
          ),
      isTrue,
    );
  });

  test('confirmed deletion removes a contact from the offline copy', () async {
    final fixture = FamilyFixture();
    await fixture.start();
    addTearDown(fixture.client.dispose);
    final service = FamilyService(fixture.client);
    final contact = await service.addContact(
      userId: ownerId,
      name: 'Kerabat Simulasi',
      phoneNumber: '081234567890',
      relationship: 'Keluarga',
    );
    await service.loadContacts(ownerId);
    await service.deleteContact(contact.id);
    fixture.offline = true;
    expect((await service.loadContacts(ownerId)).items, isEmpty);
  });

  test(
    'an old family service cannot reopen cached data after sign-out',
    () async {
      final fixture = FamilyFixture();
      await fixture.start();
      addTearDown(fixture.client.dispose);
      final service = FamilyService(fixture.client);
      await service.loadContacts(ownerId);
      await fixture.client.auth.signOut(scope: SignOutScope.local);
      await expectLater(
        service.loadContacts(ownerId),
        throwsA(isA<AppAuthException>()),
      );
    },
  );
}
