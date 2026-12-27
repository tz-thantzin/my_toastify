part of '../toastify.dart';

/// Toasts deeper in the stack stay alive but are not painted.
const _maxStackedToasts = 3;

/// Default width cap for minimal, centered, and corner toasts.
const _compactMaxWidth = 420.0;

class _ToastStackHost extends StatefulWidget {
  final ToastDetails details;
  final int stackIndex;
  final VoidCallback onDismiss;
  final VoidCallback onPauseTimer;
  final VoidCallback onResumeTimer;

  const _ToastStackHost({
    required this.details,
    required this.stackIndex,
    required this.onDismiss,
    required this.onPauseTimer,
    required this.onResumeTimer,
  });

  @override
  State<_ToastStackHost> createState() => _ToastStackHostState();
}

class _ToastStackHostState extends State<_ToastStackHost>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _visibility;
  late final Animation<Offset> _slide;
  AnimationController? _progressController;
  bool _isDismissing = false;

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

    if (details.showProgressBar && details.isAutoDismissible) {
      _progressController = AnimationController(
        vsync: this,
        duration: details.duration,
      )..forward();
    }
  }

  @override
  void dispose() {
    _visibility.dispose();
    _controller.dispose();
    _progressController?.dispose();
    super.dispose();
  }

  void _animateOut() {
    if (_isDismissing) return;

    _isDismissing = true;
    _controller.reverse().then((_) => widget.onDismiss());
  }

  void _pauseTimer() {
    if (!widget.details.pauseOnInteraction) return;

    widget.onPauseTimer();
    _progressController?.stop();
  }

  void _resumeTimer() {
    if (!widget.details.pauseOnInteraction) return;

    widget.onResumeTimer();
    _progressController?.forward();
  }

  @override
  Widget build(BuildContext context) {
    final ToastDetails(:id, :position) = widget.details;
    final stackIndex = widget.stackIndex;

    if (stackIndex == -1 || stackIndex >= _maxStackedToasts) {
      return const SizedBox.shrink();
    }

    final layout = _ToastLayout.resolve(context, widget.details, stackIndex);

    return Positioned(
      top: layout.top,
      bottom: layout.bottom,
      left: 0,
      right: 0,
      child: Padding(
        padding: layout.padding,
        child: Align(
          alignment: layout.alignment,
          child: _constrainWidth(
            _AnimatedToast(
              id: id,
              fade: _visibility,
              slide: _slide,
              scale: layout.scale,
              position: position,
              // A swiped toast is already off screen, so skip the exit animation.
              onSwiped: widget.onDismiss,
              onPauseTimer: _pauseTimer,
              onResumeTimer: _resumeTimer,
              child: _ToastContent(
                details: widget.details,
                onTap: _animateOut,
                progress: _progressController,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _constrainWidth(Widget toast) {
    final ToastDetails(:style, :position, :widthFactor) = widget.details;
    final isCompact =
        style == ToastStyle.minimal || position.isCenter || position.isCorner;
    final maxWidth = widget.details.maxWidth ??
        (isCompact ? _compactMaxWidth : double.infinity);

    final constrained = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: toast,
    );

    return widthFactor == null
        ? constrained
        : FractionallySizedBox(widthFactor: widthFactor, child: constrained);
  }
}

class _AnimatedToast extends StatelessWidget {
  final String id;
  final Animation<double> fade;
  final Animation<Offset> slide;
  final double scale;
  final ToastPosition position;
  final VoidCallback onSwiped;
  final VoidCallback onPauseTimer;
  final VoidCallback onResumeTimer;
  final Widget child;

  const _AnimatedToast({
    required this.id,
    required this.fade,
    required this.slide,
    required this.scale,
    required this.position,
    required this.onSwiped,
    required this.onPauseTimer,
    required this.onResumeTimer,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => MouseRegion(
        onEnter: (_) => onPauseTimer(),
        onExit: (_) => onResumeTimer(),
        child: GestureDetector(
          onLongPressStart: (_) => onPauseTimer(),
          onLongPressEnd: (_) => onResumeTimer(),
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
  final double scale;

  const _ToastLayout({
    required this.top,
    required this.bottom,
    required this.padding,
    required this.alignment,
    required this.scale,
  });

  factory _ToastLayout.resolve(
    BuildContext context,
    ToastDetails details,
    int stackIndex,
  ) {
    final ToastDetails(:position, :style, :horizontalAlignment) = details;
    final safeArea = MediaQuery.viewPaddingOf(context);

    // Banners touch the screen edge and pad their own content instead.
    double edgeInset(double safeInset) => style == ToastStyle.banner
        ? stackIndex * 20.0
        : safeInset + 16 + stackIndex * 16.0;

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
      scale: 1 - stackIndex * 0.05,
    );
  }
}

class _ToastContent extends StatelessWidget {
  final ToastDetails details;
  final VoidCallback onTap;
  final Animation<double>? progress;

  const _ToastContent({
    required this.details,
    required this.onTap,
    this.progress,
  });

  bool get _isMinimal => details.style == ToastStyle.minimal;

  bool get _isBanner => details.style == ToastStyle.banner;

  ToastifyThemeData get _theme => details.theme ?? const ToastifyThemeData();

  Color get _accentColor => _theme.accentFor(details.type);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final foregroundColor = _foregroundColor(colorScheme);
    final action = details.action;
    final progress = this.progress;

    return Semantics(
      container: true,
      liveRegion: details.announceToScreenReader,
      label: details.semanticLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Container(
            width: double.infinity,
            constraints: BoxConstraints(minHeight: _isBanner ? 120 : 60),
            padding: _padding(MediaQuery.viewPaddingOf(context)),
            decoration: _decoration(colorScheme),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Padding(
                      padding: EdgeInsets.only(right: _isMinimal ? 12 : 14),
                      child: details.leading ?? _buildIcon(foregroundColor),
                    ),
                    Expanded(child: _buildText(context, foregroundColor)),
                    if (action != null)
                      Padding(
                        padding: const EdgeInsets.only(left: 16),
                        child: action,
                      ),
                  ],
                ),
                if (progress != null) ...[
                  const SizedBox(height: 12),
                  _buildCountdown(progress),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIcon(Color foregroundColor) {
    final icon = details.type.icon;
    if (!_isMinimal) return Icon(icon, color: foregroundColor);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: _accentColor.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Icon(icon, color: _accentColor),
      ),
    );
  }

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

  Widget _buildCountdown(Animation<double> progress) {
    final color = _isMinimal ? _accentColor : Colors.white;

    return AnimatedBuilder(
      animation: progress,
      builder: (context, _) => LinearProgressIndicator(
        value: 1 - progress.value,
        minHeight: 3,
        color: color,
        backgroundColor: color.withValues(alpha: 0.28),
      ),
    );
  }

  Color _foregroundColor(ColorScheme colorScheme) {
    final themeColor = _theme.foregroundColor;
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
              ? _theme.surfaceColor ?? colorScheme.surface
              : _accentColor),
      border: borderColor == null ? null : Border.all(color: borderColor),
      borderRadius: _theme.borderRadius ?? _defaultBorderRadius,
      boxShadow: details.boxShadow ?? _theme.boxShadow ?? [_defaultShadow],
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
