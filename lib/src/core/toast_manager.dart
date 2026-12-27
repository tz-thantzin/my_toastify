part of '../toastify.dart';

class _ToastManager {
  _ToastManager._();

  static final _ToastManager instance = _ToastManager._();

  static int _nextId = 0;

  /// Toasts in an overlay, oldest first, including those animating out.
  final List<_ToastEntry> _entries = [];

  Iterable<_ToastEntry> get _active =>
      _entries.where((toast) => toast.isActive);

  /// The counter keeps ids unique when several toasts share a timestamp.
  static String generateId() =>
      'toastify-${DateTime.now().microsecondsSinceEpoch}-${_nextId++}';

  /// Inserts [toast] into the overlay above [context].
  ///
  /// [onRemoved] runs once the toast has left the overlay.
  void show(
    BuildContext context,
    _ToastEntry toast, {
    VoidCallback? onRemoved,
  }) {
    final overlay = Overlay.of(context);

    final duplicate =
        _active.withDeduplicationKey(toast.details.deduplicationKey);
    if (duplicate != null) dismiss(duplicate, ToastDismissReason.replaced);

    final overlayEntry = OverlayEntry(
      builder: (_) => _ToastStackHost(
        details: toast.details,
        handle: toast.handle,
        stackIndex: _stackIndexOf(toast),
        isLeaving: !toast.isActive,
        onDismiss: (reason) => dismiss(toast, reason),
        onExited: () => _remove(toast),
      ),
    )..addListener(() => _forgetIfUnmounted(toast));

    toast
      ..overlayEntry = overlayEntry
      ..onRemoved = onRemoved;
    _entries.add(toast);
    overlay.insert(overlayEntry);
  }

  /// Applies [details] to a toast, whether it is visible or still queued.
  void update(_ToastEntry toast, ToastDetails details) {
    toast.details = details;
    _rebuild(toast);
  }

  /// Starts removing [toast], animating it out if it can be seen.
  ///
  /// Returns `false` if the toast was already gone.
  bool dismiss(_ToastEntry toast, ToastDismissReason reason) {
    if (!toast.isActive) return false;

    toast
      ..isActive = false
      ..dismissReason = reason;

    final overlayEntry = toast.overlayEntry;
    // A queued toast has nothing to remove; its controller will skip it.
    if (overlayEntry == null) return true;

    final isOnScreen =
        overlayEntry.mounted && _stackIndexOf(toast) < _maxStackedToasts;
    isOnScreen ? _rebuild(toast) : _whenUnlocked(() => _remove(toast));
    return true;
  }

  ToastHandle? handleOf(String id) => _active.withId(id)?.handle;

  bool dismissById(String id) => _dismiss(_active.withId(id));

  bool dismissFirst() => _dismiss(_active.firstOrNull);

  bool dismissLast() => _dismiss(_active.lastOrNull);

  void dismissAll() => _active.toList().forEach(_dismiss);

  bool _dismiss(_ToastEntry? toast) =>
      toast != null && dismiss(toast, ToastDismissReason.programmatic);

  void _remove(_ToastEntry toast) {
    if (!_entries.remove(toast)) return;

    toast.overlayEntry!
      ..remove()
      ..dispose();
    toast.onRemoved?.call();
    toast.notifyDismissed();

    // The rest of the stack moves up to fill the gap.
    _entries.forEach(_rebuild);
  }

  /// Drops a toast whose overlay was torn down before it could be dismissed.
  void _forgetIfUnmounted(_ToastEntry toast) {
    if (toast.overlayEntry!.mounted) return;

    toast.isActive = false;
    _entries.remove(toast);
  }

  void _rebuild(_ToastEntry toast) => _whenUnlocked(() {
        if (_entries.contains(toast)) toast.overlayEntry!.markNeedsBuild();
      });

  /// Toasts are often dismissed from `dispose`, where the tree is locked, so
  /// [changeOverlay] waits for the current frame to finish.
  void _whenUnlocked(VoidCallback changeOverlay) {
    final scheduler = SchedulerBinding.instance;
    if (scheduler.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      scheduler.addPostFrameCallback((_) => changeOverlay());
    } else {
      changeOverlay();
    }
  }

  /// Depth of [toast] among toasts sharing its style and position, where the
  /// newest is `0`. Returns `-1` once the toast has been removed.
  int _stackIndexOf(_ToastEntry toast) => _entries.reversed
      .where(
        (other) =>
            other.details.style == toast.details.style &&
            other.details.position == toast.details.position,
      )
      .toList(growable: false)
      .indexOf(toast);
}
