import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:capora/main.dart';

void main() {
  testWidgets('Capora end-to-end navigation & shelter tabs', (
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
    expect(find.text('Shelter Dashboard'), findsOneWidget);

    await tester.tap(find.text('Shelters'));
    await tester.pumpAndSettle();
    expect(find.text('Capora Central Haven'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Network Connectivity'), 250);
    expect(find.text('Network Connectivity'), findsOneWidget);
  });
}
