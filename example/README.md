# Toastify example app

This example app is organized as a small catalog of copy-paste friendly toast scenarios.

Run it with `flutter run` from this directory, then select a demo to try its controls.

The catalog includes live progress updates, loading toasts that follow a
`Future`, custom toast bodies, controller queues, deduplication, shared themes,
screen-reader announcements, and corner/center placement.

<img src="../display/demos/live_toasts.gif" alt="Toastify live toast showcase" width="800" />

The v2 notification tools are also available as a combined preview:

<img src="../display/demos/v2_features.gif" alt="Toastify v2 feature showcase" width="800" />

Run `flutter run -d chrome --web-port 5184` and open `/?demo=features` to replay
the v2 preview sequence.

## Animated examples

### Upload with progress

Updates one toast from 0% to its final result.

![Loading toast counting up to 100 percent and turning into a success toast](../display/demos/upload_progress.gif)

### Follow a successful request

Turns a loading toast into a success message.

![Loading toast turning into a success message](../display/demos/promise_success.gif)

### Follow a failing request

Turns a loading toast into an error message.

![Loading toast turning into an error message](../display/demos/promise_error.gif)

### Custom toast body

Draws a message card with its own close button.

![Custom message card dismissed with its close button](../display/demos/custom_body.gif)

### Minimal success card

Uses `ToastStyle.minimal` and a countdown bar.

![Minimal success toast appearing and dismissing](../display/demos/minimal.gif)

### Top success snackbar

Shows a success toast at the top of the screen.

![Top success snackbar appearing and dismissing](../display/demos/top_success.gif)

### Bottom error snackbar

Shows an error toast at the bottom of the screen.

![Bottom error snackbar appearing and dismissing](../display/demos/bottom_error.gif)

### Top info banner

Shows a full-width announcement banner at the top.

![Top info banner appearing and dismissing](../display/demos/top_banner.gif)

### Bottom warning banner

Shows a warning banner at the bottom.

![Bottom warning banner appearing and dismissing](../display/demos/bottom_banner.gif)

### Half-width bottom-right banner

Places a half-width banner at the bottom right on wide screens.

![Half-width banner aligned to the bottom right](../display/demos/half_width.gif)

### Centered 60% banner

Centers a banner at 60% of the available width.

![Centered banner using 60 percent of the available width](../display/demos/centered.gif)

### Right-aligned snackbar with max width

Keeps the snackbar to a readable width on wide screens.

![Right-aligned snackbar constrained to a maximum width](../display/demos/max_width.gif)

### Countdown with pause

Shows remaining time; hover or press and hold to pause it.

![Toast countdown progress bar](../display/demos/countdown.gif)

### Custom leading icon

Replaces the default icon with a download icon.

![Toast with a custom leading icon](../display/demos/leading.gif)

### Banner with action

Adds an UPDATE button to the banner.

![Toast action button being pressed](../display/demos/action.gif)

### Border and shadow styling

Adds a custom outline and shadow.

![Toast with custom border and shadow](../display/demos/border_shadow.gif)

### Persistent toast with cancel action

Keeps the toast visible until its CANCEL action dismisses it.

![Persistent toast dismissed with its cancel action](../display/demos/persistent.gif)

## File structure

- `lib/main.dart` – demo shell and sectioned UI
- `lib/examples/basic_examples.dart` – baseline snackbar and banner patterns
- `lib/examples/layout_examples.dart` – width/alignment examples including bottom-right half-width web usage
- `lib/examples/customization_examples.dart` – leading widgets, actions, border/shadow and persistent toasts
- `lib/examples/live_toast_examples.dart` – in-place updates, `promise` toasts and a custom body
- `lib/examples/queue_examples.dart` – app-level controller and queued notification examples
- `lib/examples/demo_catalog.dart` – shared demo models used by the catalog UI

## Why this layout

The example code is split by concern so package users can quickly lift only the scenario they need instead of scanning one very long `main.dart` file.
