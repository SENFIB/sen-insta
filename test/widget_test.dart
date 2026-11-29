
import 'package:flutter_test/flutter_test.dart';
import 'package:sen_insta/main.dart';

void main() {
  testWidgets('SEN Insta app starts', (WidgetTester tester) async {
    await tester.pumpWidget(const SenInstaApp());

    expect(find.byType(SenInstaApp), findsOneWidget);
  });
}
