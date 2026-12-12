import 'package:flutter_test/flutter_test.dart';
import 'package:ritma/main.dart';

void main() {
  testWidgets('RITMA app displays its identity', (tester) async {
    await tester.pumpWidget(const RitmaApp());

    expect(find.text('RITMA'), findsOneWidget);
    expect(find.text('Find Your Rhythm, Finish Your Tasks.'), findsOneWidget);
  });
}
