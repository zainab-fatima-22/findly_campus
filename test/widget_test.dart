import 'package:findly_campus/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('welcome screen opens', (tester) async {
    await tester.pumpWidget(const FindlyApp());
    expect(find.text('Get started'), findsOneWidget);
  });
}
