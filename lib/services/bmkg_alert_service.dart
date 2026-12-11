import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/config/app_config.dart';
import '../models/bmkg_quake.dart';

/// Service for fetching official real-time earthquake & tsunami early warnings from BMKG.
class BmkgAlertService {
  const BmkgAlertService();

  static const String _autoQuakeUrl =
      'https://data.bmkg.go.id/DataMKG/TEWS/autogempa.json';
  static const String _feltQuakesUrl =
      'https://data.bmkg.go.id/DataMKG/TEWS/gempadirasakan.json';
  static const String _cacheKeyLatest = 'bmkg_latest_quake_cache';

  /// Fetch the latest significant earthquake from BMKG autogempa endpoint.
  Future<BmkgQuake> fetchLatestQuake() async {
    // 1. Try web backend proxy first to avoid CORS on web and use cached data
    try {
      final backendUri = Uri.parse(
        '${AppConfig.webBackendUrl}/api/bmkg?type=latest',
      );
      final res = await http
          .get(backendUri)
          .timeout(const Duration(seconds: 3));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final quakeJson =
            (data['quake'] ?? data['Infogempa']?['gempa'])
                as Map<String, dynamic>?;
        if (quakeJson != null) {
          final quake = BmkgQuake.fromJson(quakeJson);
          _cacheLatestQuake(res.body);
          return quake;
        }
      }
    } catch (_) {
      // Fallback to direct BMKG endpoint
    }

    // 2. Direct BMKG endpoint
    try {
      final res = await http
          .get(Uri.parse(_autoQuakeUrl))
          .timeout(const Duration(seconds: 4));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final quakeJson = data['Infogempa']?['gempa'] as Map<String, dynamic>?;

        if (quakeJson != null) {
          final quake = BmkgQuake.fromJson(quakeJson);
          _cacheLatestQuake(res.body);
          return quake;
        }
      }
    } catch (_) {
      // Network failure or timeout, fallback to cache
    }

    final cached = await _getCachedLatestQuake();
    if (cached != null) return cached;
    throw const FormatException(
      'Data BMKG belum tersedia; tidak menampilkan data contoh sebagai kejadian terkini.',
    );
  }

  /// Fetch the latest 15 felt earthquakes from BMKG.
  Future<List<BmkgQuake>> fetchRecentQuakes() async {
    // 1. Try web backend proxy first
    try {
      final backendUri = Uri.parse(
        '${AppConfig.webBackendUrl}/api/bmkg?type=felt',
      );
      final res = await http
          .get(backendUri)
          .timeout(const Duration(seconds: 3));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final list = data['Infogempa']?['gempa'] as List<dynamic>?;
        if (list != null && list.isNotEmpty) {
          return list
              .map((item) => BmkgQuake.fromJson(item as Map<String, dynamic>))
              .toList();
        }
      }
    } catch (_) {
      // Fallback to direct BMKG endpoint
    }

    // 2. Direct BMKG endpoint
    try {
      final res = await http
          .get(Uri.parse(_feltQuakesUrl))
          .timeout(const Duration(seconds: 4));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final list = data['Infogempa']?['gempa'] as List<dynamic>?;

        if (list != null && list.isNotEmpty) {
          return list
              .map((item) => BmkgQuake.fromJson(item as Map<String, dynamic>))
              .toList();
        }
      }
    } catch (_) {
      // Return fallback
    }

    final cached = await _getCachedLatestQuake();
    return cached == null ? [] : [cached];
  }

  Future<void> _cacheLatestQuake(String rawJson) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_cacheKeyLatest, rawJson);
    } catch (_) {}
  }

  Future<BmkgQuake?> _getCachedLatestQuake() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final str = prefs.getString(_cacheKeyLatest);
      if (str != null && str.isNotEmpty) {
        final data = jsonDecode(str) as Map<String, dynamic>;
        final quakeJson = data['Infogempa']?['gempa'] as Map<String, dynamic>?;
        if (quakeJson != null) {
          return BmkgQuake.fromJson({...quakeJson, 'isStale': true});
        }
      }
    } catch (_) {}
    return null;
  }
}
