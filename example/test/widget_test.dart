import 'package:example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('demo app includes the controller queue examples', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ToastifyDemoApp());
    await tester.scrollUntilVisible(find.text('Dismiss queued updates'), 200);

    expect(find.text('Controller and queues'), findsOneWidget);
    expect(find.text('Queue notifications'), findsOneWidget);
    expect(find.text('Dismiss queued updates'), findsOneWidget);
  });

  testWidgets('upload demo updates one toast until it completes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ToastifyDemoApp());
    await tester.tap(find.byIcon(Icons.play_arrow_rounded).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    expect(find.text('20% uploaded'), findsOneWidget);

    for (var step = 0; step < 4; step++) {
      await tester.pump(const Duration(milliseconds: 600));
    }
    await tester.pump();
    expect(find.text('Upload complete'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Upload complete'), findsNothing);
  });
}
