import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/app_config.dart';
import '../models/public_sos_event.dart';

/// Service managing volunteer assistance and nearby public emergency beacons.
class VolunteerService {
  const VolunteerService({this.client, this.httpClient});

  final SupabaseClient? client;
  final http.Client? httpClient;

  http.Client get _http => httpClient ?? http.Client();

  /// Fetch active public SOS alerts within given coordinate radius.
  Future<List<PublicSosEvent>> fetchNearbyPublicSos({
    double? lat,
    double? lng,
    double radiusM = 10000,
  }) async {
    try {
      final base = AppConfig.webBackendUrl.replaceAll(RegExp(r'/+$'), '');
      final uri = Uri.parse('$base/api/sos/public').replace(
        queryParameters: {
          if (lat != null) 'lat': lat.toString(),
          if (lng != null) 'lng': lng.toString(),
          'radius': radiusM.toString(),
        },
      );

      final resp = await _http
          .get(
            uri,
            headers: {
              'Authorization':
                  'Bearer ${client?.auth.currentSession?.accessToken ?? ''}',
            },
          )
          .timeout(const Duration(seconds: 8));
      if (resp.statusCode == 200) {
        final body = jsonDecode(resp.body) as Map<String, dynamic>;
        final data = body['data'] as List<dynamic>? ?? [];
        return data
            .map((e) => PublicSosEvent.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {}

    return const [];
  }

  /// Claim or update volunteer assistance status for an active SOS.
  Future<bool> claimSos({
    required String sosId,
    required String responderId,
    String? responderName,
    String status = 'EN_ROUTE',
  }) async {
    try {
      final base = AppConfig.webBackendUrl.replaceAll(RegExp(r'/+$'), '');
      final uri = Uri.parse('$base/api/sos/public');
      final resp = await _http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Authorization':
                  'Bearer ${client?.auth.currentSession?.accessToken ?? ''}',
            },
            body: jsonEncode({
              'sos_id': sosId,
              'responder_id': responderId,
              'responder_name': responderName ?? 'Relawan Wero',
              'status': status,
            }),
          )
          .timeout(const Duration(seconds: 8));

      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        return true;
      }
    } catch (_) {}

    return false;
  }
}
