import 'dart:convert';

import 'package:http/http.dart' as http;

class WebDemoCredentials {
  const WebDemoCredentials({required this.email, required this.password});
  final String email;
  final String password;
}

class WebDemoLoginService {
  const WebDemoLoginService();

  Future<WebDemoCredentials?> fetch({
    required bool enabled,
    required String backendUrl,
    http.Client? client,
  }) async {
    if (!enabled) return null;
    final uri = Uri.tryParse(backendUrl);
    if (uri == null ||
        !['https', 'http'].contains(uri.scheme) ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty) {
      return null;
    }
    final httpClient = client ?? http.Client();
    try {
      final response = await httpClient
          .get(uri.resolve('/api/demo/credentials'))
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) return null;
      final data = jsonDecode(response.body);
      if (data is! Map<String, dynamic> || data['success'] != true) return null;
      final credentials = data['credentials'];
      if (credentials is! Map<String, dynamic>) return null;
      final email = credentials['email'];
      final password = credentials['password'];
      if (email is! String ||
          !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email) ||
          password is! String ||
          password.length < 6) {
        return null;
      }
      return WebDemoCredentials(email: email, password: password);
    } catch (_) {
      return null;
    } finally {
      if (client == null) httpClient.close();
    }
  }
}
