import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/config/app_config.dart';
import '../core/errors/app_exceptions.dart';
import '../models/mitigation_video.dart';

class MitigationVideoService {
  const MitigationVideoService({this.client});
  final http.Client? client;

  Future<MitigationVideo?> fetch() async {
    final httpClient = client ?? http.Client();
    try {
      final response = await httpClient
          .get(Uri.parse('${AppConfig.webBackendUrl}/api/mobile/video'))
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) throw const ServerException();
      final body = jsonDecode(response.body);
      if (body is! Map || body['success'] != true) {
        throw const ServerException();
      }
      if (body['video'] == null) return null;
      final video = MitigationVideo.fromJson(body['video']);
      if (video == null) throw const ServerException();
      return video;
    } finally {
      if (client == null) httpClient.close();
    }
  }
}
