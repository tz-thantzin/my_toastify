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

  /// Toasts taking up a slot, including those animating out.
  final List<_ToastEntry> _shown = [];
  final List<_ToastEntry> _pending = [];

  /// Visible and queued toasts, oldest first.
  Iterable<_ToastEntry> get _active =>
      _shown.followedBy(_pending).where((toast) => toast.isActive);

  void _attach(BuildContext context) => _context = context;

  void _detach(BuildContext context) {
    if (!identical(_context, context)) return;

    _context = null;
    dismissAll();
    // Toasts torn down together with their overlay never report their removal.
    _shown.clear();
  }

  /// Shows a toast through the host, or queues it if there is no free slot.
  ///
  /// Returns the toast's id, either [toastId] or a generated one. Pass it to
  /// [handleOf] to update the toast, or to [dismissById] to dismiss it.
  ///
  /// Throws a [ToastifyException] if no mounted [ToastifyHost] uses this
  /// controller, if [toastId] is already in use, if the [message] is empty, or
  /// if [widthFactor] / [maxWidth] contain invalid values.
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
    ValueChanged<ToastDismissReason>? onDismissWithReason,
    bool isAutoDismissible = true,
    bool showProgressBar = false,
    double? progress,
    bool pauseOnInteraction = true,
    ToastBuilder? builder,
  }) =>
      _present(
        ToastDetails(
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
  /// final user = await controller.promise(
  ///   api.saveProfile(),
  ///   loading: 'Saving profile...',
  ///   success: (user) => 'Saved ${user.name}.',
  ///   error: (error) => 'Could not save: $error',
  /// );
  /// ```
  Future<T> promise<T>(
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
      ToastDetails(
        id: _ToastManager.generateId(),
        message: loading,
        type: ToastType.loading,
        position: position,
        style: style,
        theme: theme ?? this.theme,
        duration: duration,
      ),
    )._follow(future, success: success, error: error);
    return future;
  }

  /// The handle of a visible or queued toast, or `null` if there is none with
  /// that id.
  ToastHandle? handleOf(String id) => _active.withId(id)?.handle;

  ToastHandle _present(ToastDetails details) {
    final context = _context;
    if (context == null || !context.mounted) {
      throw const ToastifyException(
        'Cannot show toast: No mounted ToastifyHost is attached to this controller.',
      );
    }

    details._validate();
    if (_active.withId(details.id) != null) {
      throw ToastifyException(
        'A toast with id "${details.id}" is already visible or queued.',
      );
    }

    final toast = _ToastEntry(details);
    _enqueue(toast);
    return toast.handle;
  }

  void _enqueue(_ToastEntry toast) {
    if (_replaceDuplicate(toast)) return;

    if (_active.length >= maxVisibleToasts) {
      switch (queuePolicy) {
        case ToastQueuePolicy.queue:
          break;
        case ToastQueuePolicy.dropNewest:
          toast.isActive = false;
          return;
        case ToastQueuePolicy.replaceOldest:
          _ToastManager.instance
              .dismiss(_active.first, ToastDismissReason.replaced);
      }
    }

    _pending.add(toast);
    _showPending();
  }

  /// Swaps [toast] in for one with the same deduplication key, if there is one.
  bool _replaceDuplicate(_ToastEntry toast) {
    final duplicate =
        _active.withDeduplicationKey(toast.details.deduplicationKey);
    if (duplicate == null) return false;

    // A queued duplicate keeps its turn. A visible one gives up its slot, so
    // the replacement goes to the front of the queue to claim it.
    final queueIndex = _pending.indexOf(duplicate);
    if (queueIndex == -1) {
      _pending.insert(0, toast);
    } else {
      _pending[queueIndex] = toast;
    }
    _ToastManager.instance.dismiss(duplicate, ToastDismissReason.replaced);
    _showPending();
    return true;
  }

  void _showPending() {
    while (_shown.length < maxVisibleToasts && _pending.isNotEmpty) {
      final context = _context;
      if (context == null || !context.mounted) return;

      final toast = _pending.removeAt(0);
      if (!toast.isActive) continue;

      _shown.add(toast);
      _ToastManager.instance.show(
        context,
        toast,
        onRemoved: () {
          _shown.remove(toast);
          _showPending();
        },
      );
    }
  }

  /// Dismisses a visible or queued toast by its id.
  bool dismissById(String id) => _dismiss(_active.withId(id));

  /// Dismisses the oldest toast, starting with the visible ones.
  bool dismissFirst() => _dismiss(_active.firstOrNull);

  /// Dismisses the newest toast, starting with the ones still queued.
  bool dismissLast() => _dismiss(_active.lastOrNull);

  /// Dismisses all visible toasts and clears the queue.
  void dismissAll() {
    // Newest first, so a freed slot never goes to a toast that is next in line
    // to be dismissed.
    _active.toList().reversed.forEach(_dismiss);
    _pending.clear();
  }

  bool _dismiss(_ToastEntry? toast) =>
      toast != null &&
      _ToastManager.instance.dismiss(toast, ToastDismissReason.programmatic);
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
