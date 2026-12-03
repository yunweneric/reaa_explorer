import 'dart:convert';
import 'dart:io';

import 'config.dart';

/// The app only asks. The server decides, and the server holds the secrets.
class TicketService {
  /// Returns the VIP pass issued by the server, or null if the code is rejected.
  Future<String?> unlockVip(String code) async {
    final body = await _post('/vip', {'code': code.trim()});
    return body?['pass'] as String?;
  }

  Future<void> buyTicket() async {
    if (await _post('/charge', {'ticket': 'general'}) == null) {
      throw const HttpException('failed');
    }
  }

  Future<Map<String, dynamic>?> _post(String path, Object data) async {
    final uri = Uri.parse('${AppConfig.apiUrl}$path');
    // Dart sockets do not follow Android's cleartext setting, so check here.
    const localHosts = {'127.0.0.1', '10.0.2.2'};
    if (uri.scheme != 'https' && !localHosts.contains(uri.host)) {
      throw const HttpException('HTTPS required');
    }
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 5);
    try {
      final request = await client.postUrl(uri);
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(data));
      final response = await request.close();
      final text = await utf8.decodeStream(response);
      if (response.statusCode != 200) return null;
      return jsonDecode(text) as Map<String, dynamic>;
    } finally {
      client.close();
    }
  }

  String get debugInfo => 'API: ${AppConfig.apiUrl}';
}
