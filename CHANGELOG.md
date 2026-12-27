## 2.1.0
### Added
- Added `Toastify.handleOf` and `ToastifyController.handleOf`, which return a `ToastHandle` to update a visible or queued toast in place, dismiss it, or check whether it is still active.
- Added `ToastType.loading` for toasts with a spinner and an optional `progress` value. A `switch` that lists every `ToastType` needs a case for it.
- Added `Toastify.promise` and `ToastifyController.promise` to show the outcome of a `Future`.
- Added `onDismissWithReason`, which reports every dismissal together with its `ToastDismissReason`.
- Added app-wide styling by using `ToastifyThemeData` as a `ThemeData` extension, with `copyWith`, `merge`, and `lerp`.
- Added `builder` to draw a custom toast body.

### Changed
- Timeouts and programmatic dismissals now play the exit animation, so `onDismiss` and queued toasts follow once it ends. Widget tests may need `pumpAndSettle()` before they expect a toast to be gone.
- Messages can be shorter than 5 characters. Empty messages are still rejected.
- Requires Flutter 3.27, which the package already needed to compile.

### Fixed
- `maxWidth` now also limits toasts that set `widthFactor`.
- The deprecated `ToastStyle.bannerStyle` looks like a banner again instead of a snackbar.
- Icons and actions are spaced correctly in right-to-left layouts.
- Toasts no longer stay on screen for good when newer toasts hide them while they are hovered, or when the system cancels a long press.
- Releasing a mouse press no longer restarts the countdown while the pointer is still over the toast.

## 2.0.1
### Changed
- Simplified toast, queue, and layout internals. The public API and toast appearance are unchanged.

### Fixed
- Toasts with `isAutoDismissible: false` no longer disappear after being hovered or long-pressed.
- `Toastify.dismissAll()` and same-frame deduplication now remove their overlay entries instead of leaving empty ones behind.
- Dismissing a controller's toast through `Toastify` now frees its slot, so queued toasts are no longer blocked.
- `ToastQueuePolicy.replaceOldest` now works when a replaced toast's deduplication key is reused.
- Swiping a toast away no longer throws in debug mode when other toasts change right afterwards.
- `semanticLabel` now replaces the title and message for screen readers instead of being read along with them.

## 2.0.0
### Added
- Added `ToastifyHost` and `ToastifyController` for app-level toast management without passing a page `BuildContext` to each call.
- Added controller methods to show notifications, dismiss by ID, dismiss the first or last toast, and dismiss all toasts.
- Added per-controller visible toast limits and queue, drop-newest, and replace-oldest overflow policies.
- Added deduplication keys so repeated updates replace stale notifications.
- Added reusable `ToastifyThemeData` styling for toast colors, surfaces, corners, and shadows.
- Added screen-reader live region announcements with custom semantic labels.
- Added top-left, top-right, bottom-left, bottom-right, and center position presets.
- Added widget tests for host lifecycle, queues, deduplication, and accessibility labels.

## 1.3.0
### Added
- Added an optional countdown progress bar for auto-dismissing toasts.
- Added hover and long-press pausing for toast auto-dismiss timers.
- Added `ToastStyle.minimal`, a compact theme-aware card with semantic accents.

### Improved
- Auto-dismiss countdowns now preserve their remaining time while paused.

## 1.2.0
### Added
- Added `widthFactor` for fractional toast widths.
- Added `maxWidth` for responsive width constraints.
- Added `ToastHorizontalAlignment` to support start, center, end, and stretch placement.

### Changed
- Refactored toast layout internals for cleaner, more maintainable code structure.
- Updated the example app into a clearer demo catalog with focused example sections.
- Expanded the `example` folder with dedicated layout and customization examples.
- Improved README API documentation for the new layout options.

### Fixed
- Applied `borderColor` and `boxShadow` consistently to toast decoration.
- Fixed the web/banner layout flow for half-width bottom-right placement.
- Fixed the syntax issue in `toast_widget.dart` that caused web compilation to fail.
- Fixed remaining auto-dismiss timers when overlay entries are disposed externally, improving widget test stability.
- Fixed pending auto-dismiss timers so widget tests can dispose toast overlays cleanly after manual dismissal.

## 1.1.2
- Add API description.

## 1.1.1
- Modify min dart sdk 3.9 to 3.0.
- Optimize source code.

## 1.1.0
- Add custom appear and dismiss animation.

## 1.0.1
- Add error handling.

## 1.0.0
### Stable Release
- Added `onDismiss` callback to handle actions when a toast is dismissed.
- Introduced `isAutoDismissible` flag to control automatically disappear.
- Added manual dismissal methods:
  - `dismissById(id)` to dismiss a specific toast by its unique ID.
  - `dismissFirst()` to dismiss the first toast in the queue.
  - `dismissLast()` to dismiss the most recently added toast.

## 0.0.3
- Modify README.md.

## 0.0.2
- Modify README.md.

## 0.0.1
### Initial Release
- Introduced `Toastify`, a customizable toast notification system for Flutter.
- Added support for:
  - Overlay-based toasts with stacking and animations.
  - Two layouts: `snackBarStyle` and `bannerStyle`.
  - Toast directions: top or bottom.
  - Toast types: info, success, warning, error.
  - Custom leading icons and action buttons.
  - Shadow, border, and background color customization.
  - Swipe-to-dismiss gesture.
  - Multiple toasts displayed simultaneously.
