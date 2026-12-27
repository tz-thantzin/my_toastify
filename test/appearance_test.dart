import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_toastify/my_toastify.dart';

import 'helpers.dart';

const _appTheme = ToastifyThemeData(
  infoColor: Color(0xFF111111),
  successColor: Color(0xFF222222),
);

void main() {
  tearDown(Toastify.dismissAll);

  testWidgets('toasts pick up the theme from ThemeData', (tester) async {
    final context = await pumpPage(
      tester,
      theme: ThemeData(extensions: const [_appTheme]),
    );
    Toastify.show(context, message: 'Themed');
    await pumpEntrance(tester);

    expect(cardColor(tester, 'Themed'), _appTheme.infoColor);
  });

  testWidgets('a toast theme only overrides the values it sets', (
    tester,
  ) async {
    final context = await pumpPage(
      tester,
      theme: ThemeData(extensions: const [_appTheme]),
    );
    const override = ToastifyThemeData(successColor: Color(0xFF333333));
    Toastify.show(context, message: 'Info', theme: override);
    Toastify.show(
      context,
      message: 'Success',
      type: ToastType.success,
      theme: override,
    );
    await pumpEntrance(tester);

    expect(cardColor(tester, 'Info'), _appTheme.infoColor);
    expect(cardColor(tester, 'Success'), override.successColor);
  });

  testWidgets('a toast theme replaces the controller theme', (
    tester,
  ) async {
    final controller = ToastifyController(theme: _appTheme);
    await pumpHost(tester, controller);
    controller.show(message: 'Controller theme');
    controller.show(
      message: 'Toast theme',
      theme: const ToastifyThemeData(successColor: Color(0xFF333333)),
    );
    await pumpEntrance(tester);

    expect(cardColor(tester, 'Controller theme'), _appTheme.infoColor);
    expect(cardColor(tester, 'Toast theme'), Colors.blueAccent);
  });

  test('deprecated styles are aliases of their replacements', () {
    // ignore: deprecated_member_use_from_same_package
    expect(ToastStyle.snackBarStyle, ToastStyle.snackBar);
    // ignore: deprecated_member_use_from_same_package
    expect(ToastStyle.bannerStyle, ToastStyle.banner);
  });

  test('themes interpolate between light and dark values', () {
    const light = ToastifyThemeData(
      infoColor: Color(0xFF000000),
      borderRadius: BorderRadius.zero,
    );
    const dark = ToastifyThemeData(
      infoColor: Color(0xFFFFFFFF),
      borderRadius: BorderRadius.all(Radius.circular(10)),
    );

    final middle = light.lerp(dark, 0.5);

    expect(
      middle.infoColor,
      Color.lerp(light.infoColor, dark.infoColor, 0.5),
    );
    expect(middle.borderRadius, BorderRadius.circular(5));
    expect(light.lerp(null, 0.5), same(light));
  });

  testWidgets('builder replaces the body and can dismiss the toast', (
    tester,
  ) async {
    final context = await pumpPage(tester);
    final toast = Toastify.handleOf(Toastify.show(
      context,
      message: 'Custom',
      isAutoDismissible: false,
      builder: (context, toast, handle) => ColoredBox(
        color: Colors.black,
        child: TextButton(
          onPressed: handle.dismiss,
          child: Text('${toast.message} close'),
        ),
      ),
    ))!;
    await pumpEntrance(tester);
    expect(find.byIcon(Icons.info_outline), findsNothing);

    toast.update(message: 'Updated');
    await tester.pump();
    await tester.tap(find.text('Updated close'));
    await pumpExit(tester);

    expect(find.text('Updated close'), findsNothing);
  });

  testWidgets('maxWidth caps widthFactor', (tester) async {
    final context = await pumpPage(tester);
    Toastify.show(context, message: 'Capped', widthFactor: 0.9, maxWidth: 200);
    Toastify.show(
      context,
      message: 'Fraction',
      position: ToastPosition.top,
      widthFactor: 0.5,
      maxWidth: 600,
    );
    await pumpEntrance(tester);

    expect(tester.getSize(findCard('Capped')).width, 200);
    // Half of the 800px test surface minus 16px of padding on each side.
    expect(tester.getSize(findCard('Fraction')).width, 384);
  });

  for (final textDirection in TextDirection.values) {
    testWidgets('start alignment is left in ${textDirection.name}', (
      tester,
    ) async {
      final context = await pumpPage(tester, textDirection: textDirection);
      Toastify.show(
        context,
        message: 'Aligned',
        maxWidth: 200,
        horizontalAlignment: ToastHorizontalAlignment.start,
      );
      await pumpEntrance(tester);

      expect(tester.getTopLeft(findCard('Aligned')).dx, 16);
    });
  }

  testWidgets('short messages are allowed but empty ones are not', (
    tester,
  ) async {
    final context = await pumpPage(tester);
    Toastify.show(context, message: 'OK');
    await pumpEntrance(tester);

    expect(find.text('OK'), findsOneWidget);
    expect(
      () => Toastify.show(context, message: '     '),
      throwsA(isA<ToastifyException>()),
    );
  });
}
