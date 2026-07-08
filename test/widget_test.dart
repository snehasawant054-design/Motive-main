import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motive/main.dart';

void main() {
  testWidgets('App should launch', (WidgetTester tester) async {
    await tester.pumpWidget(const MotiveApp());
    expect(find.text('Motive'), findsOneWidget);
  });
}
