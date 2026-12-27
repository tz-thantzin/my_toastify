part of '../toastify.dart';

/// Exception thrown by Toastify when a toast can't be shown or updated.
///
/// Currently thrown when:
/// - The [BuildContext] is not mounted
/// - No mounted [ToastifyHost] uses the [ToastifyController]
/// - The controller already has a toast with the same id
/// - The message is empty or whitespace-only
/// - `widthFactor` or `maxWidth` is out of range
class ToastifyException implements Exception {
  /// The error message describing what went wrong.
  final String message;

  /// Creates a new [ToastifyException] with the provided [message].
  const ToastifyException(this.message);

  @override
  String toString() => 'ToastifyException: $message';
}
