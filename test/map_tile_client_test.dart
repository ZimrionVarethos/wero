import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wero/services/map_tile_client.dart';

void main() {
  test('tile HTTP failures report a safe status while successful tiles pass through', () async {
    final failures = <int?>[];
    var status = 401;
    final client = MapTileClient(
      onFailure: (_, value) => failures.add(value),
      client: MockClient((_) async => http.Response('SIMULASI', status)),
    );
    expect(
      (await client.get(Uri.parse('https://maps.example.test/tile')))
          .statusCode,
      401,
    );
    expect(failures, [401]);
    status = 200;
    expect(
      (await client.get(Uri.parse('https://maps.example.test/tile'))).body,
      'SIMULASI',
    );
    expect(failures, [401]);
    client.close();
  });
  test('network failures report an unavailable tile without logging URL or credentials', () async {
    final failures = <int?>[];
    final client = MapTileClient(
      onFailure: (_, value) => failures.add(value),
      client: MockClient(
        (_) async => throw http.ClientException('SIMULASI offline'),
      ),
    );
    await expectLater(
      client.get(Uri.parse('https://maps.example.test/tile')),
      throwsA(isA<http.ClientException>()),
    );
    expect(failures, [null]);
    client.close();
  });
  test(
    'aborted tiles during panning do not create a false map error',
    () async {
      final failures = <int?>[];
      final client = MapTileClient(
        onFailure: (_, value) => failures.add(value),
        client: MockClient(
          (request) async => throw http.RequestAbortedException(request.url),
        ),
      );
      await expectLater(
        client.get(Uri.parse('https://maps.example.test/tile')),
        throwsA(isA<http.RequestAbortedException>()),
      );
      expect(failures, isEmpty);
      client.close();
    },
  );
}
