import 'package:http/http.dart' as http;

class MapTileClient extends http.BaseClient {
  MapTileClient({required this.onFailure, http.Client? client})
    : _client = client ?? http.Client();

  final void Function(Uri uri, int? status) onFailure;
  final http.Client _client;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    try {
      final response = await _client.send(request);
      if (response.statusCode != 304 &&
          (response.statusCode < 200 || response.statusCode >= 300)) {
        onFailure(request.url, response.statusCode);
      }
      return response;
    } on http.RequestAbortedException {
      rethrow;
    } catch (_) {
      onFailure(request.url, null);
      rethrow;
    }
  }

  @override
  void close() => _client.close();
}
