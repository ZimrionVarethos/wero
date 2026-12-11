import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/config/app_config.dart';
import '../models/bmkg_quake.dart';

class BmkgAlertService {
  const BmkgAlertService();

  static const String _autoQuakeUrl =
      'https://data.bmkg.go.id/DataMKG/TEWS/autogempa.json';
  static const String _feltQuakesUrl =
      'https://data.bmkg.go.id/DataMKG/TEWS/gempadirasakan.json';
  static const String _cacheKeyLatest = 'bmkg_latest_quake_cache';

  Future<BmkgQuake> fetchLatestQuake() async {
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
    } catch (_) {}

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
    } catch (_) {}

    final cached = await _getCachedLatestQuake();
    if (cached != null) return cached;
    throw const FormatException(
      'Data BMKG belum tersedia; tidak menampilkan data contoh sebagai kejadian terkini.',
    );
  }

  Future<List<BmkgQuake>> fetchRecentQuakes() async {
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
    } catch (_) {}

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
    } catch (_) {}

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
