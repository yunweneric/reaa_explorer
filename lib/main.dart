import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:marionette_flutter/marionette_flutter.dart';

import 'buy_button.dart';
import 'config.dart';
import 'ticket_service.dart';

Future<void> main() async {
  // Marionette lets an agent drive the app. Debug builds only.
  if (kDebugMode) {
    MarionetteBinding.ensureInitialized();
  } else {
    WidgetsFlutterBinding.ensureInitialized();
  }
  await AppConfig.load();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DevFest Tickets',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.indigo)),
      home: const TicketPage(),
    );
  }
}

class TicketPage extends StatefulWidget {
  const TicketPage({super.key});

  @override
  State<TicketPage> createState() => _TicketPageState();
}

class _TicketPageState extends State<TicketPage> {
  final _service = TicketService();
  final _code = TextEditingController();
  String _status = 'General admission';
  bool _busy = false;

  Future<void> _unlock() async {
    setState(() => _busy = true);
    String status;
    try {
      status = await _service.unlockVip(_code.text)
          ? 'VIP unlocked: speaker lounge access'
          : 'Invalid code';
    } catch (_) {
      status = 'Could not reach the server';
    }
    if (!mounted) return;
    setState(() {
      _status = status;
      _busy = false;
    });
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('DevFest Tickets (demo)')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(_status, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 24),
          TextField(
            controller: _code,
            decoration: const InputDecoration(labelText: 'VIP code'),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _busy ? null : _unlock,
            child: const Text('Unlock VIP'),
          ),
          const SizedBox(height: 12),
          BuyButton(service: _service),
          const SizedBox(height: 32),
          Text(_service.debugInfo),
        ],
      ),
    );
  }
}
