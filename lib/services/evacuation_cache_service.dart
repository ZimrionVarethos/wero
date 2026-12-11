import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/evacuation_point.dart';

/// Service managing offline persistence for evacuation shelters and assembly points.
class EvacuationCacheService {
  const EvacuationCacheService();

  static const String _cacheKey = 'wero_cached_evacuation_points_v1';
  static const String _lastLatKey = 'wero_last_synced_lat';
  static const String _lastLngKey = 'wero_last_synced_lng';
  static const String _offlineMapReadyKey = 'wero_offline_map_ready_flag';
  static const String _offlineMapDateKey = 'wero_offline_map_saved_date';

  /// Check whether the user has pre-downloaded the offline map pack for their area.
  Future<bool> isOfflineMapDownloaded() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_offlineMapReadyKey) ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Mark offline map as downloaded with current date and point count.
  Future<void> setOfflineMapDownloaded({
    required bool isDownloaded,
    int pointsCount = 0,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_offlineMapReadyKey, isDownloaded);
      if (isDownloaded) {
        final now = DateTime.now();
        final dateStr =
            '${now.day}/${now.month}/${now.year} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
        await prefs.setString(_offlineMapDateKey, dateStr);
      } else {
        await prefs.remove(_offlineMapDateKey);
      }
    } catch (_) {
      rethrow;
    }
  }

  /// Returns the formatted date string when the offline map was downloaded.
  Future<String?> getOfflineMapDownloadedDate() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_offlineMapDateKey);
    } catch (_) {
      return null;
    }
  }

  /// Save last known or synced user location coordinates to local storage.
  Future<void> saveLastLocation(double lat, double lng) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_lastLatKey, lat);
      await prefs.setDouble(_lastLngKey, lng);
    } catch (_) {
      rethrow;
    }
  }

  /// Retrieve last known or synced user coordinates if available.
  Future<({double lat, double lng})?> getLastLocation() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lat = prefs.getDouble(_lastLatKey);
      final lng = prefs.getDouble(_lastLngKey);
      if (lat != null && lng != null) {
        return (lat: lat, lng: lng);
      }
    } catch (_) {
      rethrow;
    }
    return null;
  }

  /// Save loaded evacuation points to persistent local cache.
  Future<void> cachePoints(List<EvacuationPoint> points) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = points.map((p) => p.toJson()).toList();
      await prefs.setString(_cacheKey, jsonEncode(list));
    } catch (_) {
      rethrow;
    }
  }

  /// Retrieve cached evacuation points when offline or when network fails.
  Future<List<EvacuationPoint>> getCachedPoints({
    String? kind,
    String? searchQuery,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cacheKey);
      List<EvacuationPoint> all = [];
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as List;
        all = decoded
            .map(
              (item) => EvacuationPoint.fromJson(item as Map<String, dynamic>),
            )
            .toList();
      }

      if (all.isEmpty) {
        all = const [];
      }

      var filtered = all;
      if (kind != null && kind.isNotEmpty) {
        filtered = filtered.where((p) => p.kind == kind).toList();
      }
      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        final q = searchQuery.trim().toLowerCase();
        filtered = filtered.where((p) {
          final name = p.name.toLowerCase();
          final addr = p.address?.toLowerCase() ?? '';
          return name.contains(q) || addr.contains(q);
        }).toList();
      }
      return filtered;
    } catch (_) {
      return const [];
    }
  }
}
