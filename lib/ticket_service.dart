import 'dart:io';

import 'config.dart';

/// INSECURE ON PURPOSE: the app decides who is a VIP and holds the payment key.
class TicketService {
  static const _vipCode = 'DEVFEST-VIP-2026';
  static const _adminPath = '/internal/admin/tickets';

  Future<bool> unlockVip(String code) async => code.trim() == _vipCode;

  /// Calls the "payment provider" straight from the phone with the secret key.
  /// The demo host does not exist, so this always fails on a real network.
  Future<void> buyTicket() async {
    final client = HttpClient();
    try {
      final request = await client.postUrl(
        Uri.parse('${AppConfig.apiUrl}/charge'),
      );
      request.headers.set('Authorization', 'Bearer ${AppConfig.paymentApiKey}');
      final response = await request.close();
      if (response.statusCode != 200) throw const HttpException('failed');
    } finally {
      client.close();
    }
  }

  String get debugInfo =>
      'API: ${AppConfig.apiUrl}\nAdmin: ${AppConfig.apiUrl}$_adminPath';
}
