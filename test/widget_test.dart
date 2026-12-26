import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monika/app.dart';

void main() {
  testWidgets('Monika app renders welcome screen', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MonikaApp()),
    );
    await tester.pump();

    expect(find.text('SAHOJOGITA SOCIAL SYSTEM'), findsOneWidget);
  });
}