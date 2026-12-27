part of '../toastify.dart';

/// Controls what happens when a controller's visible toast limit is reached.
enum ToastQueuePolicy {
  /// Keep the new toast pending until a visible toast is dismissed.
  queue,

  /// Discard the new toast when the visible limit is reached.
  dropNewest,

  /// Dismiss the oldest toast to make room for the new toast.
  replaceOldest,
}

/// Controls toast notifications shown by a [ToastifyHost].
///
/// Create one controller and pass it to a host near the root of the app. The
/// controller can then be used by callbacks and services without passing a
/// [BuildContext] to each call.
class ToastifyController {
  /// Creates a controller with a limit on simultaneously visible toasts.
  ToastifyController({
    this.maxVisibleToasts = 3,
    this.queuePolicy = ToastQueuePolicy.queue,
    this.theme,
  }) : assert(maxVisibleToasts > 0);

  /// Maximum number of this controller's toasts shown at the same time.
  final int maxVisibleToasts;

  /// Policy used when [maxVisibleToasts] has been reached.
  final ToastQueuePolicy queuePolicy;

  /// Theme applied to controller toasts unless a toast supplies its own.
  final ToastifyThemeData? theme;

  BuildContext? _context;
  final List<ToastDetails> _active = [];
  final List<ToastDetails> _pending = [];

  void _attach(BuildContext context) => _context = context;

  void _detach(BuildContext context) {
    if (!identical(_context, context)) return;

    _context = null;
    dismissAll();
  }

  /// Shows a toast through the host and returns its generated identifier.
  ///
  /// Throws [ToastifyException] if no mounted [ToastifyHost] uses this
  /// controller.
  String show({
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
    bool isAutoDismissible = true,
    bool showProgressBar = false,
    bool pauseOnInteraction = true,
  }) {
    final context = _context;
    if (context == null || !context.mounted) {
      throw const ToastifyException(
        'Cannot show toast: No mounted ToastifyHost is attached to this controller.',
      );
    }

    final toast = ToastDetails(
      id: toastId ?? _ToastManager.generateId(),
      message: message,
      title: title,
      type: type,
      deduplicationKey: deduplicationKey,
      theme: theme ?? this.theme,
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
      isAutoDismissible: isAutoDismissible,
      showProgressBar: showProgressBar,
      pauseOnInteraction: pauseOnInteraction,
    ).._validate();

    if (_active.followedBy(_pending).any((other) => other.id == toast.id)) {
      throw ToastifyException(
        'A toast with id "${toast.id}" is already queued.',
      );
    }

    _enqueue(toast);
    return toast.id;
  }

  void _enqueue(ToastDetails toast) {
    if (_replaceDuplicate(toast)) return;

    if (_active.length < maxVisibleToasts) {
      _pending.add(toast);
      _showPending();
      return;
    }

    switch (queuePolicy) {
      case ToastQueuePolicy.queue:
        _pending.add(toast);
      case ToastQueuePolicy.dropNewest:
        break;
      case ToastQueuePolicy.replaceOldest:
        _replaceActive(_active.first, toast);
    }
  }

  /// Swaps [toast] in for one with the same deduplication key, if there is one.
  bool _replaceDuplicate(ToastDetails toast) {
    final key = toast.deduplicationKey;
    if (key == null) return false;

    final pendingIndex =
        _pending.indexWhere((other) => other.deduplicationKey == key);
    if (pendingIndex != -1) {
      _pending[pendingIndex] = toast;
      return true;
    }

    final activeIndex =
        _active.indexWhere((other) => other.deduplicationKey == key);
    if (activeIndex == -1) return false;

    _replaceActive(_active[activeIndex], toast);
    return true;
  }

  /// Dismissing [active] frees its slot, which the front of the queue takes.
  void _replaceActive(ToastDetails active, ToastDetails replacement) {
    _pending.insert(0, replacement);
    _ToastManager.instance.dismissById(active.id);
  }

  void _showPending() {
    while (_active.length < maxVisibleToasts && _pending.isNotEmpty) {
      final context = _context;
      if (context == null || !context.mounted) return;

      final toast = _pending.removeAt(0);
      _active.add(toast);
      _ToastManager.instance.show(
        context,
        toast,
        onRemoved: () {
          _active.remove(toast);
          _showPending();
        },
      );
    }
  }

  /// Dismisses a visible or queued toast by its id.
  bool dismissById(String id) {
    final pendingIndex = _pending.indexWhere((toast) => toast.id == id);
    if (pendingIndex != -1) {
      _pending.removeAt(pendingIndex);
      return true;
    }

    return _active.any((toast) => toast.id == id) &&
        _ToastManager.instance.dismissById(id);
  }

  /// Dismisses the oldest toast, starting with the visible ones.
  bool dismissFirst() {
    final toast = _active.firstOrNull ?? _pending.firstOrNull;
    return toast != null && dismissById(toast.id);
  }

  /// Dismisses the newest toast, starting with the ones still queued.
  bool dismissLast() {
    final toast = _pending.lastOrNull ?? _active.lastOrNull;
    return toast != null && dismissById(toast.id);
  }

  /// Dismisses all visible toasts and clears the queue.
  void dismissAll() {
    _pending.clear();
    for (final toast in List.of(_active)) {
      _ToastManager.instance.dismissById(toast.id);
    }
    // Toasts torn down together with their overlay never report their removal.
    _active.clear();
  }
}

/// Provides a host context for notifications controlled by [controller].
///
/// Place this around the app content beneath [MaterialApp], usually in its
/// `builder`, so notifications can be shown without passing a page context.
class ToastifyHost extends StatefulWidget {
  /// Creates a toast host.
  const ToastifyHost({
    required this.controller,
    required this.child,
    super.key,
  });

  /// Controller used to show and dismiss notifications.
  final ToastifyController controller;

  /// App content displayed inside this host.
  final Widget child;

  @override
  State<ToastifyHost> createState() => _ToastifyHostState();
}

class _ToastifyHostState extends State<ToastifyHost> {
  BuildContext? _overlayContext;

  void _detachFrom(ToastifyController controller) {
    final context = _overlayContext;
    if (context != null) controller._detach(context);
  }

  @override
  void didUpdateWidget(covariant ToastifyHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _detachFrom(oldWidget.controller);
    }
  }

  @override
  void dispose() {
    _detachFrom(widget.controller);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Overlay.wrap(
        child: Builder(
          builder: (overlayContext) {
            // Toasts need a context below the overlay they are inserted into.
            _overlayContext = overlayContext;
            widget.controller._attach(overlayContext);
            return widget.child;
          },
        ),
      );
}
