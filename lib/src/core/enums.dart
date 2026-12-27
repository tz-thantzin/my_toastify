part of '../toastify.dart';

/// Semantic type of the toast – mainly used for default coloring and icon.
enum ToastType {
  /// Neutral information message (default blue).
  info,

  /// Success/positive feedback (green).
  success,

  /// Warning that something needs attention (orange).
  warning,

  /// Error or failure (red).
  error,

  /// Work in progress (blue grey), shown with a spinner.
  ///
  /// Loading toasts never time out. Give them another type with
  /// [ToastHandle.update] once the work is done.
  loading,
}

/// Why a toast was dismissed.
enum ToastDismissReason {
  /// Its display duration ran out.
  timeout,

  /// The user tapped it.
  tap,

  /// The user swiped it away.
  swipe,

  /// A newer toast took its place, either through a shared deduplication key or
  /// [ToastQueuePolicy.replaceOldest].
  replaced,

  /// The app dismissed it through a [ToastHandle], [Toastify], or a
  /// [ToastifyController].
  programmatic,
}

/// Where the toast should appear on the screen.
enum ToastPosition {
  /// Appears at the top of the screen (under the status bar).
  top,

  /// Appears at the bottom of the screen (above the navigation bar).
  bottom,

  /// Appears in the top-left corner.
  topLeft,

  /// Appears in the top-right corner.
  topRight,

  /// Appears in the bottom-left corner.
  bottomLeft,

  /// Appears in the bottom-right corner.
  bottomRight,

  /// Appears at the center of the overlay.
  center,
}

extension on ToastPosition {
  bool get isTop =>
      this == ToastPosition.top ||
      this == ToastPosition.topLeft ||
      this == ToastPosition.topRight;

  bool get isBottom =>
      this == ToastPosition.bottom ||
      this == ToastPosition.bottomLeft ||
      this == ToastPosition.bottomRight;

  bool get isCenter => this == ToastPosition.center;

  bool get isCorner =>
      this == ToastPosition.topLeft ||
      this == ToastPosition.topRight ||
      this == ToastPosition.bottomLeft ||
      this == ToastPosition.bottomRight;
}

/// The visual style of the toast.
enum ToastStyle {
  /// Classic compact toast that appears at the edges of the screen.
  snackBar,

  /// Full-width banner that stretches across the entire width.
  /// Great for important announcements or promotional messages.
  banner,

  /// Compact card using the current theme with a color accent for the type.
  minimal;

  /// Former name of [snackBar].
  @Deprecated('Use ToastStyle.snackBar instead')
  static const snackBarStyle = snackBar;

  /// Former name of [banner].
  @Deprecated('Use ToastStyle.banner instead')
  static const bannerStyle = banner;
}

/// Horizontal placement of the toast inside the available overlay width.
enum ToastHorizontalAlignment {
  /// Pins the toast to the left side of the available width.
  start,

  /// Centers the toast horizontally.
  center,

  /// Pins the toast to the right side of the available width.
  end,

  /// Expands the toast to fill the available width.
  stretch,
}
