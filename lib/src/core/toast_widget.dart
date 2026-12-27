part of '../toastify.dart';

/// Toasts deeper in the stack stay alive but are not painted.
const _maxStackedToasts = 3;

/// Default width cap for minimal, centered, and corner toasts.
const _compactMaxWidth = 420.0;

/// How long a card takes to change color when its toast is updated.
const _restyleDuration = Duration(milliseconds: 200);

class _ToastStackHost extends StatefulWidget {
  final ToastDetails details;
  final ToastHandle handle;
  final int stackIndex;
  final bool isLeaving;
  final ValueChanged<ToastDismissReason> onDismiss;
  final VoidCallback onExited;

  const _ToastStackHost({
    required this.details,
    required this.handle,
    required this.stackIndex,
    required this.isLeaving,
    required this.onDismiss,
    required this.onExited,
  });

  @override
  State<_ToastStackHost> createState() => _ToastStackHostState();
}

class _ToastStackHostState extends State<_ToastStackHost>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _visibility;
  late final Animation<Offset> _slide;

  /// Drives the countdown bar. [_timer] decides when the toast times out.
  late final AnimationController _countdown;
  _PausableTimer? _timer;
  bool _isHovered = false;
  bool _isPressed = false;

  bool get _isPaused =>
      widget.details.pauseOnInteraction && (_isHovered || _isPressed);

  bool get _isHidden =>
      widget.stackIndex == -1 || widget.stackIndex >= _maxStackedToasts;

  bool get _showsCountdown =>
      widget.details.showProgressBar && widget.details._timesOut;

  @override
  void initState() {
    super.initState();
    final details = widget.details;

    _controller = AnimationController(
      vsync: this,
      duration: details.animationDuration,
    )..forward();
    _visibility = CurvedAnimation(
      parent: _controller,
      curve: details.appearCurve,
      reverseCurve: details.dismissCurve,
    );
    _slide = Tween<Offset>(
      begin: switch (details.position) {
        ToastPosition.center => Offset.zero,
        final position when position.isTop => const Offset(0, -0.8),
        _ => const Offset(0, 0.8),
      },
      end: Offset.zero,
    ).animate(_visibility);

    _countdown = AnimationController(vsync: this);
    _restartTimer();
  }

  @override
  void didUpdateWidget(covariant _ToastStackHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isLeaving) {
      if (!oldWidget.isLeaving) _animateOut();
      return;
    }

    // A hidden toast is no longer told when the pointer leaves.
    if (_isHidden) _setInteraction(isHovered: false, isPressed: false);
    if (widget.details != oldWidget.details) _restartTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _countdown.dispose();
    _visibility.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _animateOut() {
    _stopTimer();
    _controller.reverse().then((_) => widget.onExited());
  }

  /// A swiped toast is already off screen, so it skips the exit animation.
  void _handleSwipe() {
    widget.onDismiss(ToastDismissReason.swipe);
    widget.onExited();
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
    _countdown.stop();
  }

  void _restartTimer() {
    _stopTimer();
    if (!widget.details._timesOut) return;

    _countdown
      ..duration = widget.details.duration
      ..value = 0;
    _timer = _PausableTimer(
      widget.details.duration,
      () => widget.onDismiss(ToastDismissReason.timeout),
    );
    _syncTimer();
  }

  /// Runs the timer, or holds it while the user interacts with the toast.
  void _syncTimer() {
    final timer = _timer;
    if (timer == null) return;

    if (_isPaused) {
      timer.pause();
      _countdown.stop();
    } else {
      timer.start();
      if (_showsCountdown) _countdown.forward();
    }
  }

  void _setInteraction({bool? isHovered, bool? isPressed}) {
    _isHovered = isHovered ?? _isHovered;
    _isPressed = isPressed ?? _isPressed;
    _syncTimer();
  }

  @override
  Widget build(BuildContext context) {
    if (_isHidden) return const SizedBox.shrink();

    final details = widget.details;
    final layout = _ToastLayout.resolve(context, details, widget.stackIndex);

    return Positioned(
      top: layout.top,
      bottom: layout.bottom,
      left: 0,
      right: 0,
      child: Padding(
        padding: layout.padding,
        child: Align(
          alignment: layout.alignment,
          child: LayoutBuilder(
            builder: (context, constraints) => SizedBox(
              width: math.min(
                constraints.maxWidth * (details.widthFactor ?? 1),
                layout.maxWidth,
              ),
              child: IgnorePointer(
                ignoring: widget.isLeaving,
                child: _AnimatedToast(
                  id: details.id,
                  fade: _visibility,
                  slide: _slide,
                  scale: layout.scale,
                  position: details.position,
                  onSwiped: _handleSwipe,
                  onHover: (isHovered) => _setInteraction(isHovered: isHovered),
                  onPress: (isPressed) => _setInteraction(isPressed: isPressed),
                  child: _ToastContent(
                    details: details,
                    theme: _resolveTheme(context),
                    handle: widget.handle,
                    onTap: () => widget.onDismiss(ToastDismissReason.tap),
                    countdown: _showsCountdown ? _countdown : null,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  ToastifyThemeData _resolveTheme(BuildContext context) {
    final appTheme = Theme.of(context).extension<ToastifyThemeData>() ??
        const ToastifyThemeData();
    return appTheme.merge(widget.details.theme);
  }
}

class _AnimatedToast extends StatelessWidget {
  final String id;
  final Animation<double> fade;
  final Animation<Offset> slide;
  final double scale;
  final ToastPosition position;
  final VoidCallback onSwiped;
  final ValueChanged<bool> onHover;
  final ValueChanged<bool> onPress;
  final Widget child;

  const _AnimatedToast({
    required this.id,
    required this.fade,
    required this.slide,
    required this.scale,
    required this.position,
    required this.onSwiped,
    required this.onHover,
    required this.onPress,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => MouseRegion(
        onEnter: (_) => onHover(true),
        onExit: (_) => onHover(false),
        child: GestureDetector(
          onLongPressStart: (_) => onPress(true),
          onLongPressEnd: (_) => onPress(false),
          onLongPressCancel: () => onPress(false),
          child: FadeTransition(
            opacity: fade,
            child: SlideTransition(
              position: slide,
              child: Transform.scale(
                scale: scale,
                alignment: switch (position) {
                  ToastPosition.center => Alignment.center,
                  _ when position.isTop => Alignment.topCenter,
                  _ => Alignment.bottomCenter,
                },
                child: Dismissible(
                  key: ValueKey(id),
                  onDismissed: (_) => onSwiped(),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      );
}

/// Placement of a toast inside the overlay for its position and stack depth.
class _ToastLayout {
  final double? top;
  final double? bottom;
  final EdgeInsets padding;
  final Alignment alignment;
  final double maxWidth;
  final double scale;

  const _ToastLayout({
    required this.top,
    required this.bottom,
    required this.padding,
    required this.alignment,
    required this.maxWidth,
    required this.scale,
  });

  factory _ToastLayout.resolve(
    BuildContext context,
    ToastDetails details,
    int stackIndex,
  ) {
    final ToastDetails(
      :position,
      :style,
      :horizontalAlignment,
      :widthFactor,
    ) = details;
    final safeArea = MediaQuery.viewPaddingOf(context);

    // Banners touch the screen edge and pad their own content instead.
    double edgeInset(double safeInset) => style == ToastStyle.banner
        ? stackIndex * 20.0
        : safeInset + 16 + stackIndex * 16.0;

    // An explicit width factor is a deliberate choice, so it isn't capped.
    final isCompact = widthFactor == null &&
        (style == ToastStyle.minimal || position.isCenter || position.isCorner);

    return _ToastLayout(
      top: position.isBottom ? null : 0,
      bottom: position.isTop ? null : 0,
      padding: position.isCenter
          ? const EdgeInsets.all(16)
          : EdgeInsets.only(
              left: 16,
              right: 16,
              top: position.isTop ? edgeInset(safeArea.top) : 0,
              bottom: position.isBottom ? edgeInset(safeArea.bottom) : 0,
            ),
      alignment: switch (position) {
        ToastPosition.topLeft => Alignment.topLeft,
        ToastPosition.topRight => Alignment.topRight,
        ToastPosition.bottomLeft => Alignment.bottomLeft,
        ToastPosition.bottomRight => Alignment.bottomRight,
        ToastPosition.center => Alignment.center,
        ToastPosition.top || ToastPosition.bottom => switch (
              horizontalAlignment) {
            ToastHorizontalAlignment.start => Alignment.topLeft,
            ToastHorizontalAlignment.end => Alignment.topRight,
            ToastHorizontalAlignment.center ||
            ToastHorizontalAlignment.stretch =>
              Alignment.topCenter,
          },
      },
      maxWidth:
          details.maxWidth ?? (isCompact ? _compactMaxWidth : double.infinity),
      scale: 1 - stackIndex * 0.05,
    );
  }
}

class _ToastContent extends StatelessWidget {
  final ToastDetails details;
  final ToastifyThemeData theme;
  final ToastHandle handle;
  final VoidCallback onTap;
  final Animation<double>? countdown;

  const _ToastContent({
    required this.details,
    required this.theme,
    required this.handle,
    required this.onTap,
    this.countdown,
  });

  bool get _isMinimal => details.style == ToastStyle.minimal;

  bool get _isBanner => details.style == ToastStyle.banner;

  Color get _accentColor => theme.accentFor(details.type);

  @override
  Widget build(BuildContext context) => Semantics(
        container: true,
        liveRegion: details.announceToScreenReader,
        label: details.semanticLabel,
        child: Material(
          color: Colors.transparent,
          child: details.builder?.call(context, details, handle) ??
              _buildCard(context),
        ),
      );

  Widget _buildCard(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final foregroundColor = _foregroundColor(colorScheme);
    final action = details.action;
    final progressBar = _buildProgressBar();

    return InkWell(
      onTap: onTap,
      child: AnimatedContainer(
        duration: _restyleDuration,
        constraints: BoxConstraints(minHeight: _isBanner ? 120 : 60),
        padding: _padding(MediaQuery.viewPaddingOf(context)),
        decoration: _decoration(colorScheme),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Padding(
                  padding:
                      EdgeInsetsDirectional.only(end: _isMinimal ? 12 : 14),
                  child: details.leading ?? _buildLeading(foregroundColor),
                ),
                Expanded(child: _buildText(context, foregroundColor)),
                if (action != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 16),
                    child: action,
                  ),
              ],
            ),
            if (progressBar != null) ...[
              const SizedBox(height: 12),
              progressBar,
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLeading(Color foregroundColor) {
    if (!_isMinimal) return _buildTypeIcon(foregroundColor);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: _accentColor.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: _buildTypeIcon(_accentColor),
      ),
    );
  }

  Widget _buildTypeIcon(Color color) => switch (details.type) {
        ToastType.info => Icon(Icons.info_outline, color: color),
        ToastType.success => Icon(Icons.check_circle_outline, color: color),
        ToastType.warning => Icon(Icons.warning_amber_outlined, color: color),
        ToastType.error => Icon(Icons.error_outline, color: color),
        ToastType.loading => SizedBox.square(
            dimension: 24,
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: CircularProgressIndicator(strokeWidth: 2.5, color: color),
            ),
          ),
      };

  Widget _buildText(BuildContext context, Color foregroundColor) {
    final title = details.title;

    return ExcludeSemantics(
      // A custom label replaces the visible text instead of being read with it.
      excluding: details.semanticLabel != null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Text(
              title,
              style: details.titleTextStyle ??
                  context.defaultTitleStyle.copyWith(
                    color: foregroundColor,
                    fontSize: _isMinimal ? 15 : 17,
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
          ],
          Text(
            details.message,
            style: details.messageTextStyle ??
                context.defaultMessageStyle.copyWith(
                  color: foregroundColor,
                  fontSize: _isMinimal ? 14 : 15,
                ),
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  /// The progress of a loading toast, or the time left for any other type.
  Widget? _buildProgressBar() {
    final progress = details.progress;
    if (details.type == ToastType.loading && progress != null) {
      return _buildBar(progress);
    }

    final countdown = this.countdown;
    if (countdown == null) return null;

    return AnimatedBuilder(
      animation: countdown,
      builder: (context, _) => _buildBar(1 - countdown.value),
    );
  }

  Widget _buildBar(double value) {
    final color = _isMinimal ? _accentColor : Colors.white;

    return LinearProgressIndicator(
      value: value,
      minHeight: 3,
      color: color,
      backgroundColor: color.withValues(alpha: 0.28),
    );
  }

  Color _foregroundColor(ColorScheme colorScheme) {
    final themeColor = theme.foregroundColor;
    if (themeColor != null) return themeColor;
    if (!_isMinimal) return Colors.white;

    final backgroundColor = details.backgroundColor;
    if (backgroundColor == null) return colorScheme.onSurface;

    return switch (ThemeData.estimateBrightnessForColor(backgroundColor)) {
      Brightness.dark => Colors.white,
      Brightness.light => Colors.black,
    };
  }

  EdgeInsets _padding(EdgeInsets safeArea) {
    if (_isMinimal) {
      return const EdgeInsets.symmetric(horizontal: 16, vertical: 14);
    }
    if (!_isBanner) return const EdgeInsets.all(24);

    final isTop = details.position.isTop;
    return EdgeInsets.only(
      left: 24,
      right: 24,
      top: isTop ? safeArea.top + 28 : 24,
      bottom: isTop ? 24 : safeArea.bottom + 28,
    );
  }

  BoxDecoration _decoration(ColorScheme colorScheme) {
    final borderColor =
        details.borderColor ?? (_isMinimal ? colorScheme.outlineVariant : null);

    return BoxDecoration(
      color: details.backgroundColor ??
          (_isMinimal
              ? theme.surfaceColor ?? colorScheme.surface
              : _accentColor),
      border: borderColor == null ? null : Border.all(color: borderColor),
      borderRadius: theme.borderRadius ?? _defaultBorderRadius,
      boxShadow: details.boxShadow ?? theme.boxShadow ?? [_defaultShadow],
    );
  }

  BorderRadius get _defaultBorderRadius {
    if (_isMinimal) return BorderRadius.circular(18);
    if (!_isBanner) return BorderRadius.circular(14);

    const corner = Radius.circular(28);
    return details.position.isTop
        ? const BorderRadius.vertical(bottom: corner)
        : const BorderRadius.vertical(top: corner);
  }

  BoxShadow get _defaultShadow => _isMinimal
      ? BoxShadow(
          color: Colors.black.withValues(alpha: 0.12),
          blurRadius: 18,
          offset: const Offset(0, 6),
        )
      : BoxShadow(
          color: Colors.black.withValues(alpha: 0.32),
          blurRadius: 20,
          offset: const Offset(0, 8),
        );
}
