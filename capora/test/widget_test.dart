import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:capora/main.dart';

void main() {
  testWidgets('Capora app renders splash and navigates to shell', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CaporaApp());
    expect(find.text('Capora'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Welcome to Capora'), findsOneWidget);
  });
}
