import 'dart:ui';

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
Future<BuildContext> pumpPage(WidgetTester tester) async {
  await tester.pumpWidget(const MaterialApp(home: Scaffold()));
  return tester.element(find.byType(Scaffold));
}

/// Builds pending toasts and lets their entrance animation finish.
Future<void> pumpEntrance(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 450));
}

int overlayChildCount(WidgetTester tester) {
  var count = 0;
  tester.renderObject(find.byType(Overlay)).visitChildren((_) => count++);
  return count;
}

void main() {
  testWidgets('controller shows and dismisses a toast through its host', (
    tester,
  ) async {
    final controller = ToastifyController();

    await pumpHost(tester, controller);

    final id = controller.show(
      title: 'Saved',
      message: 'Changes saved through the host controller.',
      isAutoDismissible: false,
    );
    await pumpEntrance(tester);

    expect(find.text('Changes saved through the host controller.'),
        findsOneWidget);
    expect(controller.dismissById(id), isTrue);
    await tester.pumpAndSettle();
    expect(
        find.text('Changes saved through the host controller.'), findsNothing);
  });

  testWidgets('controller rejects show calls after its host is removed', (
    tester,
  ) async {
    final controller = ToastifyController();

    await pumpHost(tester, controller);
    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));

    expect(
      () => controller.show(message: 'This should fail without a host.'),
      throwsA(isA<ToastifyException>()),
    );
  });

  testWidgets('controller queues toasts until a visible toast is dismissed', (
    tester,
  ) async {
    final controller = ToastifyController(maxVisibleToasts: 1);

    await pumpHost(tester, controller);

    final firstId = controller.show(
      message: 'First notification is visible.',
      isAutoDismissible: false,
    );
    controller.show(
      message: 'Second notification waits in the queue.',
      isAutoDismissible: false,
    );
    await pumpEntrance(tester);

    expect(find.text('First notification is visible.'), findsOneWidget);
    expect(find.text('Second notification waits in the queue.'), findsNothing);

    expect(controller.dismissById(firstId), isTrue);
    await pumpEntrance(tester);

    expect(
        find.text('Second notification waits in the queue.'), findsOneWidget);
  });

  testWidgets('dropNewest policy discards notifications over the limit', (
    tester,
  ) async {
    final controller = ToastifyController(
      maxVisibleToasts: 1,
      queuePolicy: ToastQueuePolicy.dropNewest,
    );

    await pumpHost(tester, controller);

    controller.show(
      message: 'First notification is visible.',
      isAutoDismissible: false,
    );
    controller.show(
      message: 'Dropped notification never appears.',
      isAutoDismissible: false,
    );
    await pumpEntrance(tester);

    expect(find.text('First notification is visible.'), findsOneWidget);
    expect(find.text('Dropped notification never appears.'), findsNothing);
    controller.dismissAll();
    await tester.pumpAndSettle();
  });

  testWidgets('replaceOldest policy shows the new toast immediately', (
    tester,
  ) async {
    final controller = ToastifyController(
      maxVisibleToasts: 1,
      queuePolicy: ToastQueuePolicy.replaceOldest,
    );

    await pumpHost(tester, controller);

    controller.show(
      message: 'Old notification is replaced.',
      isAutoDismissible: false,
    );
    controller.show(
      message: 'Newest notification takes its place.',
      isAutoDismissible: false,
    );
    await pumpEntrance(tester);

    expect(find.text('Old notification is replaced.'), findsNothing);
    expect(find.text('Newest notification takes its place.'), findsOneWidget);
    controller.dismissAll();
    await tester.pumpAndSettle();
  });

  testWidgets('minimal toast uses the dark theme surface and type accent', (
    tester,
  ) async {
    final theme = ThemeData.dark(useMaterial3: true);

    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () => Toastify.show(
                context,
                title: 'Saved',
                message: 'Your changes are ready.',
                type: ToastType.success,
                style: ToastStyle.minimal,
              ),
              child: const Text('Show minimal'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Show minimal'));
    await pumpEntrance(tester);

    final card = tester
        .widgetList<Container>(
          find.ancestor(
              of: find.text('Saved'), matching: find.byType(Container)),
        )
        .firstWhere((widget) => widget.decoration is BoxDecoration);
    expect(
        (card.decoration! as BoxDecoration).color, theme.colorScheme.surface);
    expect(tester.getSize(find.byWidget(card)).width, lessThanOrEqualTo(420));
    expect(tester.widget<Text>(find.text('Saved')).style?.color,
        theme.colorScheme.onSurface);
    expect(tester.widget<Icon>(find.byIcon(Icons.check_circle_outline)).color,
        Colors.green);

    Toastify.dismissAll();
    await tester.pumpAndSettle();
  });

  testWidgets('deduplication replaces an active controller toast', (
    tester,
  ) async {
    final controller = ToastifyController(maxVisibleToasts: 1);

    await pumpHost(tester, controller);

    controller.show(
      title: 'Syncing',
      message: 'One background task is running.',
      deduplicationKey: 'background-sync',
      isAutoDismissible: false,
    );
    await pumpEntrance(tester);

    controller.show(
      title: 'Syncing',
      message: 'Three background tasks are running.',
      deduplicationKey: 'background-sync',
      isAutoDismissible: false,
    );
    await pumpEntrance(tester);

    expect(find.text('One background task is running.'), findsNothing);
    expect(find.text('Three background tasks are running.'), findsOneWidget);
    controller.dismissAll();
    await tester.pumpAndSettle();
  });

  testWidgets('custom semantic label is exposed by the toast', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () => Toastify.show(
                context,
                title: 'Payment received',
                message: 'Your receipt is ready to view.',
                semanticLabel:
                    'Payment received. Your receipt is ready to view.',
                position: ToastPosition.topRight,
                isAutoDismissible: false,
              ),
              child: const Text('Show accessible toast'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Show accessible toast'));
    await pumpEntrance(tester);

    expect(
      find.bySemanticsLabel(
        'Payment received. Your receipt is ready to view.',
      ),
      findsOneWidget,
    );
    Toastify.dismissAll();
    await tester.pumpAndSettle();
  });

  testWidgets('shows toast with fractional width and end alignment', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 600));

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () {
                  Toastify.show(
                    context,
                    title: 'Web Layout',
                    message: 'Half-width toast aligned to the right.',
                    style: ToastStyle.banner,
                    position: ToastPosition.bottom,
                    widthFactor: 0.5,
                    horizontalAlignment: ToastHorizontalAlignment.end,
                  );
                },
                child: const Text('Show'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Show'));
    await pumpEntrance(tester);

    expect(find.text('Web Layout'), findsOneWidget);
    expect(find.text('Half-width toast aligned to the right.'), findsOneWidget);

    Toastify.dismissAll();
    await tester.pumpAndSettle();
  });

  testWidgets('rejects invalid widthFactor', (tester) async {
    final context = await pumpPage(tester);

    expect(
      () => Toastify.show(
        context,
        message: 'Invalid width factor',
        widthFactor: 2,
      ),
      throwsA(isA<ToastifyException>()),
    );
  });

  testWidgets('persistent toast stays visible after being hovered', (
    tester,
  ) async {
    final context = await pumpPage(tester);
    Toastify.show(
      context,
      message: 'Upload is still running.',
      isAutoDismissible: false,
    );
    await pumpEntrance(tester);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.text('Upload is still running.')));
    await tester.pump();
    await mouse.moveTo(Offset.zero);
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();

    expect(find.text('Upload is still running.'), findsOneWidget);
    Toastify.dismissAll();
    await tester.pumpAndSettle();
  });

  testWidgets('dismissAll leaves nothing behind in the overlay', (
    tester,
  ) async {
    final context = await pumpPage(tester);
    final initialCount = overlayChildCount(tester);

    Toastify.show(context, message: 'First notification.');
    Toastify.show(context, message: 'Second notification.');
    await pumpEntrance(tester);
    expect(overlayChildCount(tester), initialCount + 2);

    Toastify.dismissAll();
    await tester.pumpAndSettle();
    expect(overlayChildCount(tester), initialCount);
  });

  testWidgets('deduplicating within a frame keeps a single overlay entry', (
    tester,
  ) async {
    final context = await pumpPage(tester);
    final initialCount = overlayChildCount(tester);

    for (var count = 1; count <= 3; count++) {
      Toastify.show(
        context,
        message: '$count sync tasks are running.',
        deduplicationKey: 'background-sync',
      );
    }
    await pumpEntrance(tester);

    expect(find.text('3 sync tasks are running.'), findsOneWidget);
    expect(overlayChildCount(tester), initialCount + 1);
    Toastify.dismissAll();
    await tester.pumpAndSettle();
  });

  testWidgets('Toastify.dismissAll frees the slots of a controller', (
    tester,
  ) async {
    final controller = ToastifyController(maxVisibleToasts: 1);
    await pumpHost(tester, controller);

    controller.show(
      message: 'First notification is visible.',
      isAutoDismissible: false,
    );
    await pumpEntrance(tester);
    Toastify.dismissAll();
    controller.show(
      message: 'Second notification takes the slot.',
      isAutoDismissible: false,
    );
    await pumpEntrance(tester);

    expect(find.text('Second notification takes the slot.'), findsOneWidget);
    controller.dismissAll();
    await tester.pumpAndSettle();
  });

  testWidgets('replaceOldest policy accepts the key of a replaced toast', (
    tester,
  ) async {
    final controller = ToastifyController(
      maxVisibleToasts: 1,
      queuePolicy: ToastQueuePolicy.replaceOldest,
    );
    await pumpHost(tester, controller);

    controller.show(
      message: 'Sync has started.',
      deduplicationKey: 'background-sync',
      isAutoDismissible: false,
    );
    controller.show(message: 'Profile updated.', isAutoDismissible: false);
    controller.show(
      message: 'Sync has finished.',
      deduplicationKey: 'background-sync',
      isAutoDismissible: false,
    );
    await pumpEntrance(tester);

    expect(find.text('Sync has finished.'), findsOneWidget);
    expect(find.text('Profile updated.'), findsNothing);
    controller.dismissAll();
    await tester.pumpAndSettle();
  });

  testWidgets('swiped toast is removed without its exit animation', (
    tester,
  ) async {
    final context = await pumpPage(tester);
    var dismissCount = 0;
    Toastify.show(
      context,
      message: 'Swipe this notification away.',
      animationDuration: const Duration(seconds: 1),
      isAutoDismissible: false,
      onDismiss: () => dismissCount++,
    );
    await tester.pumpAndSettle();

    await tester.fling(
      find.text('Swipe this notification away.'),
      const Offset(600, 0),
      2000,
    );
    for (var frame = 0; frame < 40; frame++) {
      await tester.pump(const Duration(milliseconds: 20));
    }

    expect(dismissCount, 1);
    expect(find.text('Swipe this notification away.'), findsNothing);
  });
}
