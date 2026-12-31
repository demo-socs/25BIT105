import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:capora/main.dart';

void main() {
  testWidgets('Capora splash transitions to onboarding and app shell', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CaporaApp());
    expect(find.text('Capora'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2000));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Capora'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
