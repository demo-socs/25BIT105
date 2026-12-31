import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:capora/main.dart';

void main() {
  testWidgets('Capora flow: splash -> onboarding -> auth -> app shell', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CaporaApp());
    expect(find.text('Capora'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2000));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Capora'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Sign In to Capora'), findsOneWidget);
    await tester.tap(find.text('Use Demo Admin Account'));
    await tester.pump();
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
