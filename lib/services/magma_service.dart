import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/config/app_config.dart';
import '../models/magma_data.dart';

class MagmaService {
  const MagmaService({this.client});
  final http.Client? client;

  Future<MagmaData> publication(String id) => _load(
    'publication_${id.replaceAll(':', '_')}',
    '/api/magma/publications?id=${Uri.encodeQueryComponent(id)}',
  );
  Future<MagmaData> volcanoes() => _load('volcanoes', '/api/magma/volcanoes');
  Future<MagmaData> reports(String code) {
    if (!RegExp(r'^[A-Z0-9]{2,10}$').hasMatch(code)) {
      throw const FormatException('Kode gunung tidak valid');
    }
    return _load('reports_$code', '/api/magma/reports/$code');
  }

  Future<MagmaData> _load(String key, String path) async {
    final prefs = await SharedPreferences.getInstance();
    final network = client ?? http.Client();
    try {
      final response = await network
          .get(Uri.parse('${AppConfig.webBackendUrl}$path'))
          .timeout(const Duration(seconds: 30));
      if (response.statusCode != 200) {
        throw const FormatException('Layanan MAGMA belum tersedia');
      }
      final raw = jsonDecode(response.body) as Map<String, dynamic>;
      final data = MagmaData.fromJson(raw);
      await prefs.setString('wero_magma_$key', response.body);
      return data;
    } catch (_) {
      final cached = prefs.getString('wero_magma_$key');
      if (cached != null) {
        return MagmaData.fromJson(
          jsonDecode(cached) as Map<String, dynamic>,
          offline: true,
        );
      }
      rethrow;
    } finally {
      if (client == null) network.close();
    }
  }
}
