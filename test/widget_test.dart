import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/main.dart';

void main() {
  testWidgets('App renders empty home screen', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('GrowCrafter Academy'), findsOneWidget);
  });
}
