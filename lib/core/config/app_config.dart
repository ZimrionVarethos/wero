import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../models/map_configuration.dart';

abstract final class AppConfig {
  static const String appName = 'Wero';

  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://rxoqjkgfldnicjaxsygt.supabase.co',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_SuO6iZs_gLX8WA3daPRhMA_rFDnUYXK',
  );

  static bool get isSupabaseConfigured =>
      supabaseUrl.isNotEmpty &&
      supabaseAnonKey.isNotEmpty &&
      supabaseUrl != 'https://placeholder-project.supabase.co';

  static const String _nativeBackendUrl = String.fromEnvironment(
    'BACKEND_URL',
    defaultValue: 'https://wero-mu.vercel.app',
  );

  static String get webBackendUrl => resolveBackendUrl(
    isWeb: kIsWeb,
    pageUri: Uri.base,
    nativeUrl: _nativeBackendUrl,
  );

  static String resolveBackendUrl({
    required bool isWeb,
    required Uri pageUri,
    required String nativeUrl,
  }) {
    if (isWeb &&
        pageUri.path.startsWith('/app/') &&
        (pageUri.scheme == 'https' || pageUri.scheme == 'http')) {
      return pageUri.origin;
    }
    return nativeUrl.replaceAll(RegExp(r'/+$'), '');
  }

  static bool get isGeminiConfigured => webBackendUrl.isNotEmpty;

  static bool get isHostedWebDemo =>
      resolveHostedWebDemo(isWeb: kIsWeb, pageUri: Uri.base);

  static bool resolveHostedWebDemo({
    required bool isWeb,
    required Uri pageUri,
  }) =>
      isWeb &&
      (pageUri.scheme == 'https' || pageUri.scheme == 'http') &&
      pageUri.path.startsWith('/app/') &&
      pageUri.queryParameters['demo'] == '1';

  static MapConfiguration? _dynamicMaps;
  static Future<bool>? _pendingConfig;
  static DateTime? _configFetchedAt;
  static bool useFcm = false;

  static MapConfiguration get mapConfiguration =>
      _dynamicMaps ?? const MapConfiguration();
  static String get mapboxToken => mapConfiguration.mapboxToken;
  static bool get isMapboxConfigured => mapConfiguration.supportsMapbox;

  static const String cachedCommunityPrefix = 'siagaku_community_cache_';
  static const String lastSyncedTimestampKey = 'siagaku_last_synced_at';
  static const String offlineModePrefKey = 'siagaku_offline_mode';

  static Future<bool> loadDynamicConfig({
    http.Client? client,
    bool force = false,
  }) {
    if (_pendingConfig case final pending?) return pending;
    if (!force &&
        _configFetchedAt != null &&
        DateTime.now().difference(_configFetchedAt!) <
            const Duration(minutes: 5)) {
      return Future.value(true);
    }
    final pending = _fetchDynamicConfig(client);
    _pendingConfig = pending;
    return pending.whenComplete(() => _pendingConfig = null);
  }

  static Future<bool> _fetchDynamicConfig(http.Client? client) async {
    if (webBackendUrl.isEmpty) return false;
    final httpClient = client ?? http.Client();
    try {
      final response = await httpClient
          .get(Uri.parse('$webBackendUrl/api/config'))
          .timeout(const Duration(seconds: 4));
      if (response.statusCode != 200) return false;
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['success'] != true) return false;
      useFcm = data['notificationProvider'] == 'fcm';
      final token = data['mapboxToken'];
      final preference = data['mapProvider'];
      if (preference == 'osm') {
        _dynamicMaps = const MapConfiguration(enabled: false);
      } else if (token is String && token.trim().startsWith('pk.')) {
        _dynamicMaps = MapConfiguration(mapboxToken: token.trim());
      }
      _configFetchedAt = DateTime.now();
      return true;
    } catch (_) {
      return false;
    } finally {
      if (client == null) httpClient.close();
    }
  }
}
