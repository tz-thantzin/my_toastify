part of '../toastify.dart';

/// A timer that picks up where it left off after being paused.
class _PausableTimer {
  _PausableTimer(this._remaining, this._onTimeout);

  final VoidCallback _onTimeout;
  final Stopwatch _stopwatch = Stopwatch();
  Duration _remaining;
  Timer? _timer;

  void start() {
    if (_timer != null) return;

    _stopwatch
      ..reset()
      ..start();
    _timer = Timer(_remaining, _onTimeout);
  }

  void pause() {
    if (_timer == null) return;

    cancel();
    _remaining -= _stopwatch.elapsed;
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
    _stopwatch.stop();
  }
}
