import 'package:flutter_test/flutter_test.dart';
import 'package:shorts_studio/main.dart';

void main() {
  testWidgets('App starts', (WidgetTester tester) async {
    await tester.pumpWidget(const ShortsStudioApp());
    expect(find.text('on Tap'), findsWidgets);
  });
}
