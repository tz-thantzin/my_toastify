import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

part 'core/enums.dart';
part 'core/exceptions.dart';
part 'core/models.dart';
part 'core/pausable_timer.dart';
part 'core/toast_handle.dart';
part 'core/toast_manager.dart';
part 'core/toast_widget.dart';
part 'core/toast_host.dart';
part 'extensions/context_x.dart';

/// Main entry point for showing and controlling toasts.
class Toastify {
  Toastify._();

  static final _manager = _ToastManager.instance;

  /// Shows a new toast notification.
  ///
  /// Returns the toast's id, either [toastId] or a generated one. Pass it to
  /// [handleOf] to update the toast, or to [dismissById] to dismiss it.
  ///
  /// Throws a [ToastifyException] if the [context] is not mounted, if the
  /// [message] is empty, or if [widthFactor] / [maxWidth] contain invalid
  /// values.
  static String show(
    BuildContext context, {
    required String message,
    String? toastId,
    String? title,
    ToastType type = ToastType.info,
    String? deduplicationKey,
    ToastifyThemeData? theme,
    String? semanticLabel,
    bool announceToScreenReader = true,
    ToastPosition position = ToastPosition.bottom,
    ToastStyle style = ToastStyle.snackBar,
    TextStyle? titleTextStyle,
    TextStyle? messageTextStyle,
    Widget? leading,
    Widget? action,
    Color? backgroundColor,
    Color? borderColor,
    List<BoxShadow>? boxShadow,
    double? widthFactor,
    double? maxWidth,
    ToastHorizontalAlignment horizontalAlignment =
        ToastHorizontalAlignment.stretch,
    Duration duration = const Duration(seconds: 3),
    Curve appearCurve = Curves.easeOutBack,
    Curve dismissCurve = Curves.easeInBack,
    Duration animationDuration = const Duration(milliseconds: 400),
    VoidCallback? onDismiss,
    ValueChanged<ToastDismissReason>? onDismissWithReason,
    bool isAutoDismissible = true,
    bool showProgressBar = false,
    double? progress,
    bool pauseOnInteraction = true,
    ToastBuilder? builder,
  }) =>
      _present(
        context,
        ToastDetails(
          id: toastId ?? _ToastManager.generateId(),
          message: message,
          title: title,
          type: type,
          deduplicationKey: deduplicationKey,
          theme: theme,
          semanticLabel: semanticLabel,
          announceToScreenReader: announceToScreenReader,
          position: position,
          style: style,
          titleTextStyle: titleTextStyle,
          messageTextStyle: messageTextStyle,
          leading: leading,
          action: action,
          backgroundColor: backgroundColor,
          borderColor: borderColor,
          boxShadow: boxShadow,
          widthFactor: widthFactor,
          maxWidth: maxWidth,
          horizontalAlignment: horizontalAlignment,
          duration: duration,
          appearCurve: appearCurve,
          dismissCurve: dismissCurve,
          animationDuration: animationDuration,
          onDismiss: onDismiss,
          onDismissWithReason: onDismissWithReason,
          isAutoDismissible: isAutoDismissible,
          showProgressBar: showProgressBar,
          progress: progress,
          pauseOnInteraction: pauseOnInteraction,
          builder: builder,
        ),
      ).id;

  /// Shows a loading toast that turns into the outcome of [future].
  ///
  /// [success] and [error] build the final message, which stays visible for
  /// [duration]. Nothing more is shown if the user dismisses the loading toast
  /// first. Returns [future], so its value can be awaited directly:
  ///
  /// ```dart
  /// final user = await Toastify.promise(
  ///   context,
  ///   api.saveProfile(),
  ///   loading: 'Saving profile...',
  ///   success: (user) => 'Saved ${user.name}.',
  ///   error: (error) => 'Could not save: $error',
  /// );
  /// ```
  static Future<T> promise<T>(
    BuildContext context,
    Future<T> future, {
    required String loading,
    required String Function(T value) success,
    required String Function(Object error) error,
    ToastPosition position = ToastPosition.bottom,
    ToastStyle style = ToastStyle.snackBar,
    ToastifyThemeData? theme,
    Duration duration = const Duration(seconds: 3),
  }) {
    _present(
      context,
      ToastDetails(
        id: _ToastManager.generateId(),
        message: loading,
        type: ToastType.loading,
        position: position,
        style: style,
        theme: theme,
        duration: duration,
      ),
    )._follow(future, success: success, error: error);
    return future;
  }

  static ToastHandle _present(BuildContext context, ToastDetails details) {
    if (!context.mounted) {
      throw const ToastifyException(
        'Cannot show toast: The provided BuildContext is not mounted. '
        'Make sure the widget is still in the tree when calling Toastify.show().',
      );
    }

    details._validate();
    final toast = _ToastEntry(details);
    _manager.show(context, toast);
    return toast.handle;
  }

  /// The handle of a visible toast, or `null` if there is none with that id.
  static ToastHandle? handleOf(String id) => _manager.handleOf(id);

  /// Dismisses a toast by its id.
  ///
  /// Returns `true` if a toast with that id was visible.
  static bool dismissById(String id) => _manager.dismissById(id);

  /// Dismisses the oldest visible toast.
  ///
  /// Returns `true` if a toast was dismissed.
  static bool dismissFirst() => _manager.dismissFirst();

  /// Dismisses the newest visible toast.
  ///
  /// Returns `true` if a toast was dismissed.
  static bool dismissLast() => _manager.dismissLast();

  /// Dismisses **all** currently visible toasts.
  static void dismissAll() => _manager.dismissAll();
}
