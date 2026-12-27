part of '../toastify.dart';

/// Shared visual tokens for toast notifications.
///
/// Add it to [ThemeData.extensions] to style every toast in the app, with
/// separate values for light and dark themes. Set it on a [ToastifyController],
/// or pass it to a single toast, to override individual values of the app theme.
class ToastifyThemeData extends ThemeExtension<ToastifyThemeData> {
  /// Creates reusable toast styling.
  const ToastifyThemeData({
    this.infoColor,
    this.successColor,
    this.warningColor,
    this.errorColor,
    this.loadingColor,
    this.surfaceColor,
    this.foregroundColor,
    this.borderRadius,
    this.boxShadow,
  });

  /// Accent for informational notifications.
  final Color? infoColor;

  /// Accent for successful notifications.
  final Color? successColor;

  /// Accent for warning notifications.
  final Color? warningColor;

  /// Accent for error notifications.
  final Color? errorColor;

  /// Accent for loading notifications.
  final Color? loadingColor;

  /// Surface used by minimal style notifications.
  final Color? surfaceColor;

  /// Foreground color for text and icons.
  final Color? foregroundColor;

  /// Shared border radius for the toast card.
  final BorderRadiusGeometry? borderRadius;

  /// Shared shadow list.
  final List<BoxShadow>? boxShadow;

  /// Accent for [type], falling back to the package default color.
  Color accentFor(ToastType type) => switch (type) {
        ToastType.info => infoColor ?? Colors.blueAccent,
        ToastType.success => successColor ?? Colors.green,
        ToastType.warning => warningColor ?? Colors.orangeAccent,
        ToastType.error => errorColor ?? Colors.redAccent,
        ToastType.loading => loadingColor ?? Colors.blueGrey,
      };

  /// Returns this theme with the values set in [other] taking precedence.
  ToastifyThemeData merge(ToastifyThemeData? other) => copyWith(
        infoColor: other?.infoColor,
        successColor: other?.successColor,
        warningColor: other?.warningColor,
        errorColor: other?.errorColor,
        loadingColor: other?.loadingColor,
        surfaceColor: other?.surfaceColor,
        foregroundColor: other?.foregroundColor,
        borderRadius: other?.borderRadius,
        boxShadow: other?.boxShadow,
      );

  @override
  ToastifyThemeData copyWith({
    Color? infoColor,
    Color? successColor,
    Color? warningColor,
    Color? errorColor,
    Color? loadingColor,
    Color? surfaceColor,
    Color? foregroundColor,
    BorderRadiusGeometry? borderRadius,
    List<BoxShadow>? boxShadow,
  }) =>
      ToastifyThemeData(
        infoColor: infoColor ?? this.infoColor,
        successColor: successColor ?? this.successColor,
        warningColor: warningColor ?? this.warningColor,
        errorColor: errorColor ?? this.errorColor,
        loadingColor: loadingColor ?? this.loadingColor,
        surfaceColor: surfaceColor ?? this.surfaceColor,
        foregroundColor: foregroundColor ?? this.foregroundColor,
        borderRadius: borderRadius ?? this.borderRadius,
        boxShadow: boxShadow ?? this.boxShadow,
      );

  @override
  ToastifyThemeData lerp(covariant ToastifyThemeData? other, double t) {
    if (other == null) return this;

    return ToastifyThemeData(
      infoColor: Color.lerp(infoColor, other.infoColor, t),
      successColor: Color.lerp(successColor, other.successColor, t),
      warningColor: Color.lerp(warningColor, other.warningColor, t),
      errorColor: Color.lerp(errorColor, other.errorColor, t),
      loadingColor: Color.lerp(loadingColor, other.loadingColor, t),
      surfaceColor: Color.lerp(surfaceColor, other.surfaceColor, t),
      foregroundColor: Color.lerp(foregroundColor, other.foregroundColor, t),
      borderRadius:
          BorderRadiusGeometry.lerp(borderRadius, other.borderRadius, t),
      boxShadow: BoxShadow.lerpList(boxShadow, other.boxShadow, t),
    );
  }
}

/// Builds the body of a custom toast.
///
/// Queueing, stacking, timing, animation, and swiping still work as usual, but
/// tapping only dismisses the toast if the builder calls [ToastHandle.dismiss].
typedef ToastBuilder = Widget Function(
  BuildContext context,
  ToastDetails toast,
  ToastHandle handle,
);

/// All configuration data for a single toast instance.
class ToastDetails {
  /// Unique identifier of the toast. If omitted, an auto-generated id is used.
  final String id;

  /// The main message text displayed inside the toast.
  final String message;

  /// Optional title shown above the message (bold, larger font).
  final String? title;

  /// Visual style of the toast – determines layout and stacking behaviour.
  final ToastStyle style;

  /// Position on the screen.
  final ToastPosition position;

  /// Semantic type – controls default background color and leading icon.
  final ToastType type;

  /// Optional key used to replace an existing toast with the same key.
  final String? deduplicationKey;

  /// Reusable visual styling for this toast.
  final ToastifyThemeData? theme;

  /// Optional label announced by assistive technologies.
  final String? semanticLabel;

  /// Whether this toast should be announced as a live region update.
  final bool announceToScreenReader;

  /// Custom text style for the title. Falls back to theme-based style.
  final TextStyle? titleTextStyle;

  /// Custom text style for the message. Falls back to theme-based style.
  final TextStyle? messageTextStyle;

  /// Optional widget displayed on the left side (replaces default type icon).
  final Widget? leading;

  /// Optional widget (usually a button) displayed on the trailing side.
  final Widget? action;

  /// Explicit background color. If `null`, color is derived from [type].
  final Color? backgroundColor;

  /// Optional border color for the toast container.
  final Color? borderColor;

  /// Custom box shadows. If `null`, a default subtle shadow is applied.
  final List<BoxShadow>? boxShadow;

  /// Fraction of the available overlay width used by the toast.
  ///
  /// Must be greater than `0` and less than or equal to `1`.
  ///
  /// Example: `0.5` renders the toast at half the available width.
  final double? widthFactor;

  /// Maximum width of the toast in logical pixels.
  final double? maxWidth;

  /// Horizontal placement of the toast inside the overlay bounds.
  final ToastHorizontalAlignment horizontalAlignment;

  /// How long the toast stays visible when [isAutoDismissible] is true.
  final Duration duration;

  /// Duration of the enter/exit animations.
  final Duration animationDuration;

  /// Curve used when the toast appears.
  final Curve appearCurve;

  /// Curve used when the toast is dismissed.
  final Curve dismissCurve;

  /// Called after the toast has timed out, been tapped or swiped away, or been
  /// replaced by one with the same [deduplicationKey].
  ///
  /// Not called when the app dismisses the toast, or when a
  /// [ToastifyController] replaces it. Use [onDismissWithReason] for those.
  final VoidCallback? onDismiss;

  /// Called with the reason after the toast has left the screen, whatever the
  /// reason was.
  ///
  /// Not called for queued toasts that were never shown, or when the overlay
  /// holding the toast is torn down.
  final ValueChanged<ToastDismissReason>? onDismissWithReason;

  /// Whether the toast should disappear automatically after [duration].
  ///
  /// Has no effect on [ToastType.loading], which never times out.
  final bool isAutoDismissible;

  /// Whether to show a countdown bar while the toast is visible.
  final bool showProgressBar;

  /// Completed fraction of a [ToastType.loading] toast, from `0` to `1`.
  final double? progress;

  /// Whether hover and long-press pause the auto-dismiss countdown.
  final bool pauseOnInteraction;

  /// Draws the toast body in place of the built-in design.
  final ToastBuilder? builder;

  /// Creates a new [ToastDetails] configuration object.
  const ToastDetails({
    required this.id,
    required this.message,
    this.title,
    this.type = ToastType.info,
    this.deduplicationKey,
    this.theme,
    this.semanticLabel,
    this.announceToScreenReader = true,
    this.position = ToastPosition.bottom,
    this.style = ToastStyle.snackBar,
    this.titleTextStyle,
    this.messageTextStyle,
    this.leading,
    this.action,
    this.backgroundColor,
    this.borderColor,
    this.boxShadow,
    this.widthFactor,
    this.maxWidth,
    this.horizontalAlignment = ToastHorizontalAlignment.stretch,
    this.duration = const Duration(seconds: 3),
    this.animationDuration = const Duration(milliseconds: 400),
    this.appearCurve = Curves.easeOutBack,
    this.dismissCurve = Curves.easeInBack,
    this.onDismiss,
    this.onDismissWithReason,
    this.isAutoDismissible = true,
    this.showProgressBar = false,
    this.progress,
    this.pauseOnInteraction = true,
    this.builder,
  });

  bool get _timesOut => isAutoDismissible && type != ToastType.loading;

  ToastDetails _copyWith({
    String? title,
    String? message,
    ToastType? type,
    double? progress,
    Widget? leading,
    Widget? action,
    String? semanticLabel,
    Duration? duration,
  }) =>
      ToastDetails(
        id: id,
        message: message ?? this.message,
        title: title ?? this.title,
        type: type ?? this.type,
        deduplicationKey: deduplicationKey,
        theme: theme,
        semanticLabel: semanticLabel ?? this.semanticLabel,
        announceToScreenReader: announceToScreenReader,
        position: position,
        style: style,
        titleTextStyle: titleTextStyle,
        messageTextStyle: messageTextStyle,
        leading: leading ?? this.leading,
        action: action ?? this.action,
        backgroundColor: backgroundColor,
        borderColor: borderColor,
        boxShadow: boxShadow,
        widthFactor: widthFactor,
        maxWidth: maxWidth,
        horizontalAlignment: horizontalAlignment,
        duration: duration ?? this.duration,
        animationDuration: animationDuration,
        appearCurve: appearCurve,
        dismissCurve: dismissCurve,
        onDismiss: onDismiss,
        onDismissWithReason: onDismissWithReason,
        isAutoDismissible: isAutoDismissible,
        showProgressBar: showProgressBar,
        progress: progress ?? this.progress,
        pauseOnInteraction: pauseOnInteraction,
        builder: builder,
      );

  /// Throws a [ToastifyException] if the message or sizing can't be displayed.
  void _validate() {
    if (message.trim().isEmpty) {
      throw const ToastifyException('Message must not be empty.');
    }

    final widthFactor = this.widthFactor;
    if (widthFactor != null && (widthFactor <= 0 || widthFactor > 1)) {
      throw const ToastifyException(
        'widthFactor must be greater than 0 and less than or equal to 1.',
      );
    }

    final maxWidth = this.maxWidth;
    if (maxWidth != null && maxWidth <= 0) {
      throw const ToastifyException('maxWidth must be greater than 0.');
    }
  }
}

/// A toast from the moment it is requested until it has left the screen.
class _ToastEntry {
  _ToastEntry(this.details);

  late final ToastHandle handle = ToastHandle._(this);
  ToastDetails details;

  /// `null` while the toast is waiting in a controller's queue.
  OverlayEntry? overlayEntry;

  /// Tells the controller that owns the toast, if any, that its slot is free.
  VoidCallback? onRemoved;

  /// Whether the toast is visible or queued. Turns `false` for good as soon as
  /// the toast is dismissed, even though it may still be animating out.
  bool isActive = true;
  ToastDismissReason? dismissReason;

  void notifyDismissed() {
    final reason = dismissReason!;
    final isSilent = switch (reason) {
      ToastDismissReason.programmatic => true,
      ToastDismissReason.replaced => onRemoved != null,
      _ => false,
    };
    if (!isSilent) details.onDismiss?.call();
    details.onDismissWithReason?.call(reason);
  }
}

extension on Iterable<_ToastEntry> {
  _ToastEntry? withId(String id) =>
      where((toast) => toast.details.id == id).firstOrNull;

  /// The toast that a new one with [key] replaces, if any.
  _ToastEntry? withDeduplicationKey(String? key) => key == null
      ? null
      : where((toast) => toast.details.deduplicationKey == key).firstOrNull;
}
