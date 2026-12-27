part of '../toastify.dart';

class _ToastManager {
  _ToastManager._();

  static final _ToastManager instance = _ToastManager._();

  static int _nextId = 0;

  final List<_ToastQueueEntry> _entries = [];

  /// The counter keeps ids unique when several toasts share a timestamp.
  static String generateId() =>
      'toastify-${DateTime.now().microsecondsSinceEpoch}-${_nextId++}';

  /// Inserts a toast into the overlay above [context].
  ///
  /// [onRemoved] runs however the toast is removed, while
  /// [ToastDetails.onDismiss] is skipped for programmatic dismissals.
  void show(
    BuildContext context,
    ToastDetails details, {
    VoidCallback? onRemoved,
  }) {
    final overlay = Overlay.of(context);

    final key = details.deduplicationKey;
    if (key != null) {
      final duplicate = _find((toast) => toast.details.deduplicationKey == key);
      if (duplicate != null) _remove(duplicate, notify: true);
    }

    late final _ToastQueueEntry toast;
    toast = _ToastQueueEntry(
      details: details,
      onTimeout: () => _remove(toast, notify: true),
      onRemoved: onRemoved,
    );
    toast.overlayEntry = OverlayEntry(
      builder: (_) => _ToastStackHost(
        details: details,
        stackIndex: _stackIndexOf(toast),
        onDismiss: () => _remove(toast, notify: true),
        onPauseTimer: toast.pauseTimer,
        onResumeTimer: toast.startTimer,
      ),
    )..addListener(() => _forgetIfUnmounted(toast));

    _entries.add(toast);
    overlay.insert(toast.overlayEntry);
    toast.startTimer();
  }

  bool dismissById(String id) =>
      _dismiss(_find((toast) => toast.details.id == id));

  bool dismissFirst() => _dismiss(_entries.firstOrNull);

  bool dismissLast() => _dismiss(_entries.lastOrNull);

  void dismissAll() => List.of(_entries).forEach(_remove);

  bool _dismiss(_ToastQueueEntry? toast) {
    if (toast == null) return false;

    _remove(toast);
    return true;
  }

  void _remove(_ToastQueueEntry toast, {bool notify = false}) {
    if (!_entries.remove(toast)) return;

    toast.cancelTimer();
    toast.overlayEntry
      ..remove()
      ..dispose();
    toast.onRemoved?.call();
    if (notify) toast.details.onDismiss?.call();

    // The rest of the stack moves up to fill the gap.
    for (final remaining in _entries) {
      remaining.overlayEntry.markNeedsBuild();
    }
  }

  /// Drops a toast whose overlay was torn down before it could be dismissed.
  void _forgetIfUnmounted(_ToastQueueEntry toast) {
    if (toast.overlayEntry.mounted) return;

    toast.cancelTimer();
    _entries.remove(toast);
  }

  _ToastQueueEntry? _find(bool Function(_ToastQueueEntry toast) test) =>
      _entries.where(test).firstOrNull;

  /// Depth of [toast] among toasts sharing its style and position, where the
  /// newest is `0`. Returns `-1` once the toast has been removed.
  int _stackIndexOf(_ToastQueueEntry toast) => _entries.reversed
      .where(
        (other) =>
            other.details.style == toast.details.style &&
            other.details.position == toast.details.position,
      )
      .toList(growable: false)
      .indexOf(toast);
}
