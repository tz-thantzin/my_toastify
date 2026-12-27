import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_toastify/my_toastify.dart';

import 'helpers.dart';

void main() {
  testWidgets('update changes a visible toast in place', (tester) async {
    final context = await pumpPage(tester);
    final toast = Toastify.handleOf(Toastify.show(
      context,
      title: 'Backup',
      message: 'Checking files.',
      isAutoDismissible: false,
    ))!;
    await pumpEntrance(tester);
    final initialCount = overlayChildCount(tester);

    expect(
      toast.update(message: 'Files are fine.', type: ToastType.success),
      isTrue,
    );
    await tester.pumpAndSettle();

    expect(find.text('Checking files.'), findsNothing);
    expect(find.text('Files are fine.'), findsOneWidget);
    expect(find.text('Backup'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
    expect(cardColor(tester, 'Files are fine.'), Colors.green);
    expect(overlayChildCount(tester), initialCount);

    toast.dismiss();
    await tester.pumpAndSettle();
  });

  testWidgets('a dismissed toast can no longer be used', (tester) async {
    final context = await pumpPage(tester);
    final toast =
        Toastify.handleOf(Toastify.show(context, message: 'Short lived'))!;
    await pumpEntrance(tester);
    expect(toast.isActive, isTrue);

    expect(toast.dismiss(), isTrue);
    expect(toast.isActive, isFalse);
    expect(toast.dismiss(), isFalse);
    expect(toast.update(message: 'Too late'), isFalse);

    await tester.pumpAndSettle();
    expect(find.text('Too late'), findsNothing);
  });

  testWidgets('update rejects an empty message', (tester) async {
    final context = await pumpPage(tester);
    final toast =
        Toastify.handleOf(Toastify.show(context, message: 'Valid message'))!;

    expect(
      () => toast.update(message: ' '),
      throwsA(isA<ToastifyException>()),
    );
    toast.dismiss();
    await tester.pumpAndSettle();
  });

  testWidgets('update restarts the countdown', (tester) async {
    final context = await pumpPage(tester);
    final toast = Toastify.handleOf(Toastify.show(
      context,
      message: 'First',
      showProgressBar: true,
    ))!;
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    toast.update(message: 'Second');
    await tester.pump();
    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, 1);

    await tester.pump(const Duration(seconds: 2));
    expect(toast.isActive, isTrue);
    await tester.pump(const Duration(seconds: 1));
    expect(toast.isActive, isFalse);
    await tester.pumpAndSettle();
  });

  testWidgets('update keeps a hovered toast paused', (tester) async {
    final context = await pumpPage(tester);
    final toast =
        Toastify.handleOf(Toastify.show(context, message: 'Hovered'))!;
    await pumpEntrance(tester);
    final mouse = await hoverOver(tester, 'Hovered');

    toast.update(message: 'Still hovered');
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
    expect(toast.isActive, isTrue);

    await mouse.moveTo(Offset.zero);
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    expect(toast.isActive, isFalse);
    await tester.pumpAndSettle();
  });

  testWidgets('a queued toast can be updated and dismissed', (tester) async {
    final controller = ToastifyController(maxVisibleToasts: 1);
    await pumpHost(tester, controller);
    final first = controller
        .handleOf(controller.show(message: 'First', isAutoDismissible: false))!;
    final second = controller.handleOf(
        controller.show(message: 'Second', isAutoDismissible: false))!;
    final third = controller
        .handleOf(controller.show(message: 'Third', isAutoDismissible: false))!;
    await pumpEntrance(tester);

    expect(third.isActive, isTrue);
    expect(third.update(message: 'Third, updated'), isTrue);
    expect(second.dismiss(), isTrue);
    first.dismiss();
    await pumpExit(tester);

    expect(find.text('Second'), findsNothing);
    expect(find.text('Third, updated'), findsOneWidget);
    controller.dismissAll();
    await tester.pumpAndSettle();
  });

  testWidgets('a toast dropped by dropNewest has no handle', (tester) async {
    final controller = ToastifyController(
      maxVisibleToasts: 1,
      queuePolicy: ToastQueuePolicy.dropNewest,
    );
    await pumpHost(tester, controller);
    controller.show(message: 'Kept');

    final id = controller.show(message: 'Dropped');
    expect(controller.handleOf(id), isNull);
    controller.dismissAll();
    await tester.pumpAndSettle();
  });

  testWidgets('a loading toast shows progress and never times out', (
    tester,
  ) async {
    final context = await pumpPage(tester);
    final toast = Toastify.handleOf(Toastify.show(
      context,
      message: 'Uploading',
      type: ToastType.loading,
      showProgressBar: true,
    ))!;
    await pumpEntrance(tester);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);

    toast.update(progress: 0.4);
    await tester.pump();
    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, 0.4);

    await tester.pump(const Duration(minutes: 1));
    expect(toast.isActive, isTrue);

    toast.update(message: 'Uploaded', type: ToastType.success);
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.pump(const Duration(seconds: 3));
    expect(toast.isActive, isFalse);
    await tester.pumpAndSettle();
  });

  group('promise', () {
    testWidgets('turns into a success toast and returns the value', (
      tester,
    ) async {
      final context = await pumpPage(tester);
      final completer = Completer<int>();
      final result = Toastify.promise(
        context,
        completer.future,
        loading: 'Loading items',
        success: (count) => 'Loaded $count items',
        error: (error) => 'Failed: $error',
      );
      await pumpEntrance(tester);
      expect(find.text('Loading items'), findsOneWidget);

      completer.complete(3);
      expect(await result, 3);
      await tester.pump();
      expect(find.text('Loaded 3 items'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);

      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.text('Loaded 3 items'), findsNothing);
    });

    testWidgets('turns into an error toast', (tester) async {
      final controller = ToastifyController();
      await pumpHost(tester, controller);
      final completer = Completer<int>();
      // The result is ignored on purpose: the toast already handles the error.
      controller.promise(
        completer.future,
        loading: 'Loading items',
        success: (count) => 'Loaded $count items',
        error: (error) => 'Failed: $error',
      );
      await pumpEntrance(tester);

      completer.completeError('offline');
      await pumpEntrance(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('Failed: offline'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
      controller.dismissAll();
      await tester.pumpAndSettle();
    });

    testWidgets('stays quiet when the loading toast was dismissed', (
      tester,
    ) async {
      final context = await pumpPage(tester);
      final completer = Completer<int>();
      final result = Toastify.promise(
        context,
        completer.future,
        loading: 'Loading items',
        success: (count) => 'Loaded $count items',
        error: (error) => 'Failed: $error',
      );
      await pumpEntrance(tester);
      await tester.tap(find.text('Loading items'));
      await pumpExit(tester);

      completer.complete(3);
      expect(await result, 3);
      await pumpEntrance(tester);
      expect(find.text('Loaded 3 items'), findsNothing);
    });

    testWidgets('closes the loading toast when building its message fails', (
      tester,
    ) async {
      final context = await pumpPage(tester);
      final completer = Completer<int>();
      final errors = <Object>[];
      runZonedGuarded(
        () => Toastify.promise(
          context,
          completer.future,
          loading: 'Loading items',
          success: (_) => throw StateError('no message'),
          error: (error) => 'Failed: $error',
        ),
        (error, _) => errors.add(error),
      );
      await pumpEntrance(tester);

      completer.complete(3);
      await pumpExit(tester);

      expect(find.text('Loading items'), findsNothing);
      expect(errors, [isStateError]);
    });
  });
}
