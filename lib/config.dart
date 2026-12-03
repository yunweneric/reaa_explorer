import 'package:flutter/services.dart';

/// STAGE 1 (insecure): configuration shipped as a plain text asset.
class AppConfig {
  static String apiUrl = '';
  static String paymentApiKey = '';

  static Future<void> load() async {
    final text = await rootBundle.loadString('assets/app.env');
    final values = <String, String>{};
    for (final line in text.split('\n')) {
      final i = line.indexOf('=');
      if (line.startsWith('#') || i < 0) continue;
      values[line.substring(0, i).trim()] = line.substring(i + 1).trim();
    }
    apiUrl = values['API_URL'] ?? '';
    paymentApiKey = values['PAYMENT_API_KEY'] ?? '';
  }
}
