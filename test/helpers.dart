import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_toastify/my_toastify.dart';

Future<void> pumpHost(WidgetTester tester, ToastifyController controller) =>
    tester.pumpWidget(
      MaterialApp(
        home: ToastifyHost(
          controller: controller,
          child: const Scaffold(body: Text('App content')),
        ),
      ),
    );

/// Pumps an empty page and returns a context that can show toasts.
Future<BuildContext> pumpPage(
  WidgetTester tester, {
  ThemeData? theme,
  TextDirection textDirection = TextDirection.ltr,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      builder: (context, child) => Directionality(
        textDirection: textDirection,
        child: child!,
      ),
      home: const Scaffold(),
    ),
  );
  return tester.element(find.byType(Scaffold));
}

/// Builds pending toasts and lets their entrance animation finish.
Future<void> pumpEntrance(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 450));
}

/// Moves a mouse over [message]. Move the result to [Offset.zero] to leave it.
Future<TestGesture> hoverOver(WidgetTester tester, String message) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  addTearDown(mouse.removePointer);
  await mouse.addPointer(location: Offset.zero);
  await mouse.moveTo(tester.getCenter(find.text(message)));
  await tester.pump();
  return mouse;
}

int overlayChildCount(WidgetTester tester) {
  var count = 0;
  tester.renderObject(find.byType(Overlay)).visitChildren((_) => count++);
  return count;
}

/// Lets the exit animation finish and any queued toast take the free slot.
Future<void> pumpExit(WidgetTester tester) async {
  await pumpEntrance(tester);
  await pumpEntrance(tester);
}

/// The tappable card drawn around [message].
Finder findCard(String message) =>
    find.ancestor(of: find.text(message), matching: find.byType(InkWell));

Color? cardColor(WidgetTester tester, String message) {
  final container = tester.widget<Container>(
    find
        .ancestor(of: find.text(message), matching: find.byType(Container))
        .first,
  );
  return (container.decoration! as BoxDecoration).color;
}
