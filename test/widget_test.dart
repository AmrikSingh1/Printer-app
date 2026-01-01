// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:printer_app/main.dart';

void main() {
  testWidgets('Get Started button navigates to home screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const PrinterApp());

    expect(
      find.text('Make your printing more smart with Smart App'),
      findsOneWidget,
    );

    await tester.tap(find.text('Get Started').first);
    await tester.pumpAndSettle();

    expect(find.text('Printer'), findsOneWidget);
  });
}
