import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // Add this
import 'package:bemaxo/app.dart'; // Import where BemaxoApp is defined

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // 1. Change MyApp() to ProviderScope(child: BemaxoApp())
    await tester.pumpWidget(
      const ProviderScope(
        child: BemaxoApp(),
      ),
    );

    // Note: If you removed the default counter logic from BemaxoApp, 
    // the lines below will still fail and should be updated or removed.
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });
}