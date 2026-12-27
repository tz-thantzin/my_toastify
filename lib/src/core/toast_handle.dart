part of '../toastify.dart';

/// Controls a toast after it has been shown.
///
/// ```dart
/// final id = Toastify.show(
///   context,
///   message: 'Uploading...',
///   type: ToastType.loading,
/// );
/// final upload = Toastify.handleOf(id);
///
/// upload?.update(progress: 0.8);
/// upload?.update(message: 'Upload complete.', type: ToastType.success);
/// ```
class ToastHandle {
  ToastHandle._(this._toast);

  final _ToastEntry _toast;

  /// Identifier accepted by [Toastify.dismissById].
  String get id => _toast.details.id;

  /// Whether the toast is visible or waiting in a controller's queue.
  bool get isActive => _toast.isActive;

  /// Dismisses the toast, or takes it out of the queue if it isn't visible yet.
  ///
  /// Returns `false` if the toast was already gone.
  bool dismiss() =>
      _ToastManager.instance.dismiss(_toast, ToastDismissReason.programmatic);

  /// Changes the toast in place and restarts its auto-dismiss countdown.
  ///
  /// Arguments left out keep their current value. Returns `false` if the toast
  /// was already gone, and throws a [ToastifyException] if [message] is empty.
  bool update({
    String? title,
    String? message,
    ToastType? type,
    double? progress,
    Widget? leading,
    Widget? action,
    String? semanticLabel,
    Duration? duration,
  }) {
    if (!isActive) return false;

    _ToastManager.instance.update(
      _toast,
      _toast.details._copyWith(
        title: title,
        message: message,
        type: type,
        progress: progress,
        leading: leading,
        action: action,
        semanticLabel: semanticLabel,
        duration: duration,
      ).._validate(),
    );
    return true;
  }

  /// Turns a loading toast into the outcome of [future].
  void _follow<T>(
    Future<T> future, {
    required String Function(T value) success,
    required String Function(Object error) error,
  }) {
    final updated = future.then<void>(
      (value) => update(message: success(value), type: ToastType.success),
      onError: (Object e) => update(message: error(e), type: ToastType.error),
    );
    // A loading toast never times out, so it can't be left behind when building
    // its final message fails.
    updated.whenComplete(() {
      if (_toast.details.type == ToastType.loading) dismiss();
    });
  }
}
