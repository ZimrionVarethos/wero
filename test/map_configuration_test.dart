import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wero/core/config/app_config.dart';
import 'package:wero/models/map_configuration.dart';

void main() {
  test(
    'Mapbox starts without a compiled token before runtime configuration',
    () {
      expect(AppConfig.mapboxToken, isEmpty);
      expect(AppConfig.isMapboxConfigured, isFalse);
    },
  );

  test('every selected style has a distinct source and unsupported Mapbox cannot silently render OSM', () {
    const enabled = MapConfiguration(mapboxToken: 'pk.simulation-public');
    final urls = EvacuationMapStyle.values.map(enabled.tileUrl).toSet();
    expect(urls.length, EvacuationMapStyle.values.length);
    for (final style in EvacuationMapStyle.values.where((s) => s.usesMapbox)) {
      expect(
        enabled.tileUrl(style),
        contains('/${style.styleId}/tiles/256/{z}/{x}/{y}@2x'),
      );
      expect(() => const MapConfiguration().tileUrl(style), throwsStateError);
    }
    expect(
      const MapConfiguration().defaultStyle,
      EvacuationMapStyle.openStreetMap,
    );
    expect(enabled.defaultStyle, EvacuationMapStyle.satellite);
    expect(
      enabled.tileUrl(EvacuationMapStyle.openStreetMap),
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    );
    expect(
      const MapConfiguration(mapboxToken: 'sk.simulation').supportsMapbox,
      isFalse,
    );
  });

  test('dynamic config coalesces requests, preserves working config on errors and honors explicit OSM', () async {
    var requests = 0;
    final response = Completer<http.Response>();
    final pendingClient = MockClient((request) {
      requests++;
      return response.future;
    });
    final first = AppConfig.loadDynamicConfig(
      client: pendingClient,
      force: true,
    );
    final second = AppConfig.loadDynamicConfig(
      client: pendingClient,
      force: true,
    );
    response.complete(
      http.Response(
        jsonEncode({
          'success': true,
          'mapProvider': 'mapbox',
          'mapboxToken': 'pk.simulation-public',
        }),
        200,
      ),
    );
    expect(await first, isTrue);
    expect(await second, isTrue);
    expect(requests, 1);
    expect(AppConfig.isMapboxConfigured, isTrue);
    expect(
      await AppConfig.loadDynamicConfig(
        client: MockClient((_) async => http.Response('{}', 503)),
        force: true,
      ),
      isFalse,
    );
    expect(AppConfig.isMapboxConfigured, isTrue);
    expect(
      await AppConfig.loadDynamicConfig(
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'success': true,
              'mapProvider': 'osm',
              'mapboxToken': '',
            }),
            200,
          ),
        ),
        force: true,
      ),
      isTrue,
    );
    expect(AppConfig.isMapboxConfigured, isFalse);
    expect(
      AppConfig.mapConfiguration.defaultStyle,
      EvacuationMapStyle.openStreetMap,
    );
  });
}
