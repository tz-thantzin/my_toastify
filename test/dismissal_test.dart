import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_toastify/my_toastify.dart';

import 'helpers.dart';

class _DismissesOnDispose extends StatefulWidget {
  const _DismissesOnDispose(this.toast);

  final ToastHandle toast;

  @override
  State<_DismissesOnDispose> createState() => _DismissesOnDisposeState();
}

class _DismissesOnDisposeState extends State<_DismissesOnDispose> {
  @override
  void dispose() {
    widget.toast.dismiss();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

void main() {
  group('onDismissWithReason reports', () {
    Future<void> expectReason(
      WidgetTester tester,
      ToastDismissReason expected,
      Future<void> Function(BuildContext context, ToastHandle toast) dismiss,
    ) async {
      final context = await pumpPage(tester);
      final reasons = <ToastDismissReason>[];
      final toast = Toastify.handleOf(Toastify.show(
        context,
        message: 'Watched toast',
        deduplicationKey: 'watched',
        onDismissWithReason: reasons.add,
      ))!;
      await pumpEntrance(tester);

      await dismiss(context, toast);
      await pumpExit(tester);

      expect(reasons, [expected]);
      expect(find.text('Watched toast'), findsNothing);
      Toastify.dismissAll();
      await tester.pumpAndSettle();
    }

    testWidgets('timeout', (tester) async {
      await expectReason(
        tester,
        ToastDismissReason.timeout,
        (_, __) => tester.pump(const Duration(seconds: 3)),
      );
    });

    testWidgets('tap', (tester) async {
      await expectReason(
        tester,
        ToastDismissReason.tap,
        (_, __) => tester.tap(find.text('Watched toast')),
      );
    });

    testWidgets('swipe', (tester) async {
      await expectReason(
        tester,
        ToastDismissReason.swipe,
        (_, __) => tester.fling(
          find.text('Watched toast'),
          const Offset(600, 0),
          2000,
        ),
      );
    });

    testWidgets('programmatic for a handle', (tester) async {
      await expectReason(
        tester,
        ToastDismissReason.programmatic,
        (_, toast) async => expect(toast.dismiss(), isTrue),
      );
    });

    testWidgets('programmatic for dismissAll', (tester) async {
      await expectReason(
        tester,
        ToastDismissReason.programmatic,
        (_, __) async => Toastify.dismissAll(),
      );
    });

    testWidgets('replaced for a repeated deduplication key', (tester) async {
      await expectReason(
        tester,
        ToastDismissReason.replaced,
        (context, _) async => Toastify.show(
          context,
          message: 'Newer toast',
          deduplicationKey: 'watched',
        ),
      );
    });
  });

  testWidgets('onDismiss skips dismissals made by the app', (tester) async {
    final context = await pumpPage(tester);
    final dismissed = <String>[];
    String show(String message, {String? key}) => Toastify.show(
          context,
          message: message,
          deduplicationKey: key,
          onDismiss: () => dismissed.add(message),
        );

    Toastify.dismissById(show('Dismissed by id'));
    show('Dismissed with the rest');
    Toastify.dismissAll();
    show('Replaced', key: 'sync');
    show('Timed out', key: 'sync');
    await pumpExit(tester);
    expect(dismissed, ['Replaced']);

    await tester.pump(const Duration(seconds: 3));
    await pumpExit(tester);
    expect(dismissed, ['Replaced', 'Timed out']);
  });

  testWidgets('onDismiss skips toasts replaced by their controller', (
    tester,
  ) async {
    final controller = ToastifyController();
    await pumpHost(tester, controller);
    var dismissCount = 0;
    final reasons = <ToastDismissReason>[];
    controller.show(
      message: 'Old toast',
      deduplicationKey: 'sync',
      onDismiss: () => dismissCount++,
      onDismissWithReason: reasons.add,
    );
    await pumpEntrance(tester);

    controller.show(message: 'New toast', deduplicationKey: 'sync');
    await pumpExit(tester);

    expect(dismissCount, 0);
    expect(reasons, [ToastDismissReason.replaced]);
    controller.dismissAll();
    await tester.pumpAndSettle();
  });

  for (final (name, dismiss) in [
    (
      'timing out',
      (WidgetTester tester) async {
        await tester.pump(const Duration(seconds: 3));
      }
    ),
    ('dismissAll', (WidgetTester tester) async => Toastify.dismissAll()),
  ]) {
    testWidgets('toast animates out after $name', (tester) async {
      final context = await pumpPage(tester);
      Toastify.show(context, message: 'Fading toast');
      await pumpEntrance(tester);

      await dismiss(tester);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final fade = tester.widget<FadeTransition>(
        find
            .ancestor(
              of: find.text('Fading toast'),
              matching: find.byType(FadeTransition),
            )
            .first,
      );
      expect(fade.opacity.value, lessThan(1));

      await pumpExit(tester);
      expect(find.text('Fading toast'), findsNothing);
    });
  }

  testWidgets('a leaving toast ignores further taps', (tester) async {
    final context = await pumpPage(tester);
    var undoCount = 0;
    late final ToastHandle toast;
    toast = Toastify.handleOf(Toastify.show(
      context,
      message: 'Message deleted.',
      action: TextButton(
        onPressed: () {
          undoCount++;
          toast.dismiss();
        },
        child: const Text('UNDO'),
      ),
    ))!;
    await pumpEntrance(tester);

    await tester.tap(find.text('UNDO'));
    await tester.pump();
    await tester.tap(find.text('UNDO'), warnIfMissed: false);
    await pumpExit(tester);

    expect(undoCount, 1);
  });

  testWidgets('dismissing more toasts than fit leaves nothing behind', (
    tester,
  ) async {
    final context = await pumpPage(tester);
    final initialCount = overlayChildCount(tester);
    var dismissCount = 0;
    for (var i = 0; i < 6; i++) {
      Toastify.show(
        context,
        message: 'Toast $i',
        isAutoDismissible: false,
        onDismissWithReason: (_) => dismissCount++,
      );
    }
    await pumpEntrance(tester);

    Toastify.dismissAll();
    await tester.pump();
    expect(find.text('Toast 0'), findsNothing);

    await pumpExit(tester);
    expect(dismissCount, 6);
    expect(overlayChildCount(tester), initialCount);
  });

  testWidgets('a toast can be dismissed from dispose', (tester) async {
    final controller = ToastifyController();
    Widget app(Widget child) => MaterialApp(
          home: ToastifyHost(controller: controller, child: child),
        );
    await tester.pumpWidget(app(const SizedBox.shrink()));
    final other = controller.handleOf(controller.show(
      message: 'Unrelated toast',
      isAutoDismissible: false,
    ))!;
    final toast = controller.handleOf(controller.show(
      message: 'Page toast',
      isAutoDismissible: false,
    ))!;
    await tester.pumpWidget(app(_DismissesOnDispose(toast)));
    await pumpEntrance(tester);
    expect(find.text('Page toast'), findsOneWidget);

    await tester.pumpWidget(app(const SizedBox.shrink()));
    await pumpExit(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Page toast'), findsNothing);
    expect(other.isActive, isTrue);
    controller.dismissAll();
    await tester.pumpAndSettle();
  });

  testWidgets('a hidden toast can free its slot from dispose', (tester) async {
    final controller = ToastifyController(maxVisibleToasts: 4);
    Widget app(Widget child) => MaterialApp(
          home: ToastifyHost(controller: controller, child: child),
        );
    await tester.pumpWidget(app(const SizedBox.shrink()));
    final toasts = [
      for (var i = 0; i < 5; i++)
        controller.handleOf(
            controller.show(message: 'Toast $i', isAutoDismissible: false))!,
    ];
    await tester.pumpWidget(app(_DismissesOnDispose(toasts.first)));
    await pumpEntrance(tester);
    expect(find.text('Toast 0'), findsNothing);
    expect(find.text('Toast 4'), findsNothing);

    await tester.pumpWidget(app(const SizedBox.shrink()));
    await pumpExit(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Toast 4'), findsOneWidget);
    controller.dismissAll();
    await tester.pumpAndSettle();
  });

  testWidgets('a toast hidden while hovered still times out', (tester) async {
    final context = await pumpPage(tester);
    final toast =
        Toastify.handleOf(Toastify.show(context, message: 'Hovered'))!;
    await pumpEntrance(tester);
    await hoverOver(tester, 'Hovered');

    for (var i = 0; i < 3; i++) {
      Toastify.show(context, message: 'Toast $i', isAutoDismissible: false);
    }
    await pumpEntrance(tester);
    expect(find.text('Hovered'), findsNothing);
    await tester.pump(const Duration(seconds: 3));

    expect(toast.isActive, isFalse);
    Toastify.dismissAll();
    await tester.pumpAndSettle();
  });

  testWidgets('a canceled long press resumes the countdown', (tester) async {
    final context = await pumpPage(tester);
    final toast =
        Toastify.handleOf(Toastify.show(context, message: 'Pressed'))!;
    await pumpEntrance(tester);
    final press = await tester.startGesture(
      tester.getCenter(find.text('Pressed')),
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 5));
    expect(toast.isActive, isTrue);

    await press.cancel();
    await tester.pump(const Duration(seconds: 3));
    expect(toast.isActive, isFalse);
    await tester.pumpAndSettle();
  });

  testWidgets('a mouse press does not end the pause while still hovering', (
    tester,
  ) async {
    final context = await pumpPage(tester);
    final toast =
        Toastify.handleOf(Toastify.show(context, message: 'Hovered'))!;
    await pumpEntrance(tester);
    final mouse = await hoverOver(tester, 'Hovered');

    await mouse.down(tester.getCenter(find.text('Hovered')));
    await tester.pump(const Duration(seconds: 1));
    await mouse.up();
    await tester.pump(const Duration(seconds: 5));
    expect(toast.isActive, isTrue);

    await mouse.moveTo(Offset.zero);
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    expect(toast.isActive, isFalse);
    await tester.pumpAndSettle();
  });

  testWidgets('replaceOldest keeps only the newest during an exit animation', (
    tester,
  ) async {
    final controller = ToastifyController(
      maxVisibleToasts: 1,
      queuePolicy: ToastQueuePolicy.replaceOldest,
    );
    await pumpHost(tester, controller);
    controller.show(message: 'First toast', isAutoDismissible: false);
    await pumpEntrance(tester);

    final second = controller.handleOf(controller.show(
      message: 'Second toast',
      isAutoDismissible: false,
    ))!;
    controller.show(message: 'Third toast', isAutoDismissible: false);
    await pumpExit(tester);

    expect(find.text('First toast'), findsNothing);
    expect(second.isActive, isFalse);
    expect(find.text('Third toast'), findsOneWidget);
    controller.dismissAll();
    await tester.pumpAndSettle();
    expect(find.text('Second toast'), findsNothing);
  });

  testWidgets('controller.dismissAll never shows queued toasts', (
    tester,
  ) async {
    final controller = ToastifyController(maxVisibleToasts: 1);
    await pumpHost(tester, controller);
    var dismissCount = 0;
    final toasts = [
      for (var i = 0; i < 3; i++)
        controller.handleOf(controller.show(
          message: 'Toast $i',
          onDismissWithReason: (_) => dismissCount++,
        ))!,
    ];

    controller.dismissAll();
    await pumpExit(tester);

    expect(toasts.any((toast) => toast.isActive), isFalse);
    expect(dismissCount, 1);
    expect(find.textContaining('Toast'), findsNothing);
  });

  testWidgets('swapping the host controller dismisses its toasts', (
    tester,
  ) async {
    final oldController = ToastifyController();
    final newController = ToastifyController();
    await pumpHost(tester, oldController);
    oldController.show(message: 'Old toast', isAutoDismissible: false);
    await pumpEntrance(tester);

    await pumpHost(tester, newController);
    newController.show(message: 'New toast', isAutoDismissible: false);
    await pumpExit(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Old toast'), findsNothing);
    expect(find.text('New toast'), findsOneWidget);
    newController.dismissAll();
    await tester.pumpAndSettle();
  });
}
