import 'package:flutter/material.dart';

import 'ticket_service.dart';

class BuyButton extends StatelessWidget {
  const BuyButton({super.key, required this.service});

  final TicketService service;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: () async {
        final messenger = ScaffoldMessenger.of(context);
        String message;
        try {
          await service.buyTicket();
          message = 'Ticket bought';
        } catch (_) {
          message = 'Purchase failed';
        }
        messenger.showSnackBar(SnackBar(content: Text(message)));
      },
      child: const Text('Buy ticket'),
    );
  }
}
