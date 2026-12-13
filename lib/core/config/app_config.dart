import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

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

  static String _dynamicMapboxToken = '';
  static bool useFcm = false;

  static String get mapboxToken {
    if (_dynamicMapboxToken.isNotEmpty) return _dynamicMapboxToken;
    return const String.fromEnvironment('MAPBOX_TOKEN', defaultValue: '');
  }

  static bool get isMapboxConfigured =>
      mapboxToken.isNotEmpty && mapboxToken.startsWith('pk.');

  static const String cachedCommunityPrefix = 'siagaku_community_cache_';
  static const String lastSyncedTimestampKey = 'siagaku_last_synced_at';
  static const String offlineModePrefKey = 'siagaku_offline_mode';

  static Future<void> loadDynamicConfig({http.Client? client}) async {
    if (webBackendUrl.isEmpty) return;
    final httpClient = client ?? http.Client();
    try {
      final response = await httpClient
          .get(Uri.parse('$webBackendUrl/api/config'))
          .timeout(const Duration(seconds: 4));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        useFcm = data['notificationProvider'] == 'fcm';
        final token = data['mapboxToken'] as String?;
        if (token != null && token.isNotEmpty) {
          _dynamicMapboxToken = token;
        }
      }
    } catch (_) {
    } finally {
      if (client == null) httpClient.close();
    }
  }
}
