// Demo backend. Run: PAYMENT_API_KEY=... VIP_CODE=... dart run server/server.dart
// Local teaching server only: no TLS, user accounts or rate limiting.
import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  final key = Platform.environment['PAYMENT_API_KEY'];
  final vipCode = Platform.environment['VIP_CODE'];
  if (key == null || vipCode == null) {
    stderr.writeln('Set PAYMENT_API_KEY and VIP_CODE.');
    exit(64);
  }
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 8080);
  stdout.writeln('Listening on http://127.0.0.1:8080');

  await for (final request in server) {
    var status = HttpStatus.notFound;
    Object reply = {'error': 'not found'};
    try {
      final body = jsonDecode(await utf8.decodeStream(request)) as Map;
      if (request.method == 'POST' && request.uri.path == '/vip') {
        final ok = body['code'] == vipCode;
        status = ok ? HttpStatus.ok : HttpStatus.forbidden;
        reply = ok ? {'pass': 'speaker lounge access'} : {'error': 'invalid'};
      } else if (request.method == 'POST' && request.uri.path == '/charge') {
        // A real server would call the payment provider here using `key`.
        status = HttpStatus.ok;
        reply = {'charged': true};
      }
    } catch (_) {
      status = HttpStatus.badRequest;
      reply = {'error': 'bad request'};
    }
    request.response
      ..statusCode = status
      ..headers.contentType = ContentType.json
      ..write(jsonEncode(reply));
    await request.response.close();
  }
}
