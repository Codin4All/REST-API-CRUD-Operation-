import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crud_app/main.dart';

void main() {
  testWidgets('App builds and shows the Products app bar', (WidgetTester tester) async {
    await tester.pumpWidget(const CrudApp());
    await tester.pump(); // let initState's fetch kick off

    expect(find.text('Products'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
