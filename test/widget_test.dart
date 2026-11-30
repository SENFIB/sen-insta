
import 'package:flutter_test/flutter_test.dart';
import 'package:sen_insta/app.dart';
import 'package:sen_insta/core/app_controller.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('SEN Insta app starts', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppController(),
        child: const SenInstaApp(),
      ),
    );

    expect(find.byType(SenInstaApp), findsOneWidget);
  });
}
