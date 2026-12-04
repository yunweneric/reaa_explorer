import 'package:flutter_test/flutter_test.dart';
import 'package:reaa_explorer/main.dart';

void main() {
  testWidgets('Ticket page smoke test', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('General admission'), findsOneWidget);
  });
}
