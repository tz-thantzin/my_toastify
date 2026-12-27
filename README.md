# my_toastify
[![pub package](https://img.shields.io/pub/v/my_toastify.svg)](https://pub.dev/packages/my_toastify) &nbsp;
[![GitHub license](https://img.shields.io/github/license/tz-thantzin/my_toastify)](https://github.com/tz-thantzin/my_toastify/blob/main/LICENSE) &nbsp;
[![Buy Me A Coffee](https://img.shields.io/badge/Buy%20Me%20a%20Coffee-donate-yellow.svg)](https://buymeacoffee.com/devthantziq)

A beautiful, customizable **toast notification system** for Flutter.  
Supports banners, snackbars, custom icons, actions, and multiple stacking positions.

---
<img src="display/demos/live_toasts.gif" alt="Toastify live progress, loading toasts that follow a Future, and a custom toast body" width="800" />

---
## 🚀 Features
- Overlay-based toast notifications
- Top or bottom stacking
- Three styles: **snackBar**, **banner**, and **minimal**
- Optional width + alignment controls for web and desktop layouts
- Custom icons, actions, and colors
- Auto-dismiss with animation
- Multiple toasts at once
- Swipe-to-dismiss gesture
- Customize toast animation
- Show and control toasts through an app-level host and controller
- Replace repeated notifications with deduplication keys
- Reuse shared colors, surfaces, corners, and shadows with `ToastifyThemeData`
- Announce toast updates with screen reader live regions
- Position toasts in screen corners or at the center
- Update a visible toast in place, including its progress
- Show the loading, success, and error states of a `Future` in one toast
- Style every toast through `ThemeData.extensions`
- Draw your own toast body with a `builder`

---

## 🎬 Animated examples

These GIFs show every demo in the [example app](example/README.md). Run the app to try the controls yourself.

### Upload with progress

Show a `ToastType.loading` toast and call `update` on its `ToastHandle`.

![Loading toast counting up to 100 percent and turning into a success toast](display/demos/upload_progress.gif)

### Follow a successful request

Pass a `Future` to `promise` to show its result in the same toast.

![Loading toast turning into a success message](display/demos/promise_success.gif)

### Follow a failing request

The `error` callback of `promise` builds the message when the `Future` fails.

![Loading toast turning into an error message](display/demos/promise_error.gif)

### Custom toast body

Pass a `builder` to draw your own toast.

![Custom message card dismissed with its close button](display/demos/custom_body.gif)

### Minimal success card

Use `ToastStyle.minimal` for compact, theme-aware feedback.

![Minimal success toast appearing and dismissing](display/demos/minimal.gif)

### Top success snackbar

Set `ToastPosition.top` with `ToastStyle.snackBar` for a success message.

![Top success snackbar appearing and dismissing](display/demos/top_success.gif)

### Bottom error snackbar

Use `ToastType.error` at the bottom for failed actions.

![Bottom error snackbar appearing and dismissing](display/demos/bottom_error.gif)

### Top info banner

Combine `ToastType.info`, `ToastPosition.top`, and `ToastStyle.banner` for announcements.

![Top info banner appearing and dismissing](display/demos/top_banner.gif)

### Bottom warning banner

Use `ToastType.warning` in a bottom banner for attention-worthy updates.

![Bottom warning banner appearing and dismissing](display/demos/bottom_banner.gif)

### Half-width bottom-right banner

Set `widthFactor: 0.5` and `horizontalAlignment: ToastHorizontalAlignment.end` on wide screens.

![Half-width banner aligned to the bottom right](display/demos/half_width.gif)

### Centered 60% banner

Set `widthFactor: 0.6` and `horizontalAlignment: ToastHorizontalAlignment.center`.

![Centered banner using 60 percent of the available width](display/demos/centered.gif)

### Right-aligned snackbar with max width

Set `maxWidth: 420` and `horizontalAlignment: ToastHorizontalAlignment.end`.

![Right-aligned snackbar constrained to a maximum width](display/demos/max_width.gif)

### Countdown with pause

Set `showProgressBar: true`; hover or press and hold to pause the countdown.

![Toast countdown progress bar](display/demos/countdown.gif)

### Custom leading icon

Pass a widget to `leading` to replace the default toast icon.

![Toast with a custom leading icon](display/demos/leading.gif)

### Banner with action

Pass a button to `action` to let users respond from the toast.

![Toast action button being pressed](display/demos/action.gif)

### Border and shadow styling

Use `borderColor` and `boxShadow` to customize the toast surface.

![Toast with custom border and shadow](display/demos/border_shadow.gif)

### Persistent toast with cancel action

Set `isAutoDismissible: false` and dismiss the returned ID with `Toastify.dismissById`.

![Persistent toast dismissed with its cancel action](display/demos/persistent.gif)

---

## 📦 Installation
```bash
$ flutter pub add my_toastify
```

---

## 🧠 Toast Options

### ToastDetails

| Property          | Type             | Default               | Description                              |
|-------------------|------------------|-----------------------|------------------------------------------|
| toastId           | String           | Unique ID generated   | Toast identifier for dismissing by ID    |
| message           | String           | —                     | Message text displayed in toast          |
| title             | String?          | null                  | Optional title above message             |
| type              | ToastType        | ToastType.info        | Defines color/icon scheme, including `loading` |
| position          | ToastPosition    | ToastPosition.bottom  | Where toast appears                      |
| deduplicationKey  | String?          | null                  | Replaces an existing toast with the same key |
| theme             | ToastifyThemeData? | null                | Reusable toast colors, radius, and shadows |
| semanticLabel     | String?          | null                  | Accessible label for the toast           |
| announceToScreenReader | bool          | true                  | Announce toast as a live region update   |
| style             | ToastStyle       | ToastStyle.snackBar   | Toast UI layout, including `minimal`     |
| titleTextStyle    | TextStyle?       | textTheme.titleMedium | Custom title style                       |
| messageTextStyle  | TextStyle?       | textTheme.bodyMedium  | Custom message style                     |
| leading           | Widget?          | null                  | Optional icon widget                     |
| action            | Widget?          | null                  | Optional action button                   |
| backgroundColor   | Color?           | null                  | Override default color                   |
| borderColor       | Color?           | null                  | Adds custom border                       |
| boxShadow         | List<BoxShadow>? | null                  | Shadow customization                     |
| widthFactor       | double?          | null                  | Fraction of available width to occupy    |
| maxWidth          | double?          | null                  | Maximum toast width                      |
| horizontalAlignment | ToastHorizontalAlignment | stretch       | Horizontal placement within overlay      |
| duration          | Duration         | 3 seconds             | Auto dismiss time                        |
| showProgressBar   | bool             | false                 | Show a countdown bar for auto-dismiss     |
| pauseOnInteraction| bool             | true                  | Pause countdown on hover or long-press    |
| progress          | double?          | null                  | Progress of a `loading` toast, 0 to 1    |
| builder           | ToastBuilder?    | null                  | Draws a custom toast body                |
| onDismiss         | VoidCallback?    | null                  | Callback when the toast times out or the user dismisses it |
| onDismissWithReason | ValueChanged<ToastDismissReason>? | null | Callback for every dismissal, with its reason |
| isAutoDismissible | bool             | true                  | Set false to prevent automatic dismissal |
| animationDuration | Duration         | 400ms                 | Duration of entrance/exit animation      |
| appearCurve       | Curve            | Curves.easeOutBack    | Curve for show animation                 |
| dismissCurve      | Curve            | Curves.easeInBack     | Curve for dismiss animation              |

### Live toasts

Pass the ID returned by `show` to `handleOf` to get a `ToastHandle`, which can
change the toast while it is visible or queued. Arguments you leave out keep
their value, and each update restarts the auto-dismiss countdown.
`ToastType.loading` shows a spinner and never times out:

```dart
final id = Toastify.show(
  context,
  message: 'Uploading...',
  type: ToastType.loading,
  progress: 0,
);

final upload = Toastify.handleOf(id);
upload?.update(message: '80% uploaded', progress: 0.8);
upload?.update(message: 'Upload complete.', type: ToastType.success);
```

For a toast shown by a controller, call `handleOf` on that controller.

For a single `Future`, let `promise` do the updates. It returns the same future,
so you can await the value:

```dart
final user = await Toastify.promise(
  context,
  api.saveProfile(),
  loading: 'Saving profile...',
  success: (user) => 'Saved ${user.name}.',
  error: (error) => 'Could not save: $error',
);
```

Pass a `builder` to draw your own toast. Queueing, stacking, timing, and swiping
keep working; tapping only dismisses the toast if you call `handle.dismiss`:

```dart
Toastify.show(
  context,
  message: 'Are we still on for lunch?',
  builder: (context, toast, handle) => Card(
    child: ListTile(
      title: Text(toast.message),
      trailing: IconButton(
        onPressed: handle.dismiss,
        icon: const Icon(Icons.close),
      ),
    ),
  ),
);
```

Style every toast by adding `ToastifyThemeData` to your app themes. Values set on
a toast's own theme, or on its controller's theme if it has none, take
precedence:

```dart
MaterialApp(
  theme: ThemeData(
    extensions: const [ToastifyThemeData(successColor: Color(0xFF286D65))],
  ),
  darkTheme: ThemeData.dark().copyWith(
    extensions: const [ToastifyThemeData(successColor: Color(0xFF7FD1C5))],
  ),
);
```

### v2 notification features

<img src="display/demos/v2_features.gif" alt="Toastify v2 deduplication, themes, accessibility, and positions" width="800" />

Give repeated updates the same `deduplicationKey` to replace the visible
notification instead of stacking stale updates:

```dart
toastController.show(
  title: 'Syncing',
  message: '3 background tasks are running.',
  deduplicationKey: 'background-sync',
);
```

Set shared visual tokens on the controller, or pass a `theme` to one toast.
`ToastifyThemeData` supports type colors, minimal-style surface and foreground
colors, border radius, and shadows:

```dart
final toastTheme = ToastifyThemeData(
  successColor: const Color(0xFF286D65),
  surfaceColor: const Color(0xFFF0FAF7),
  foregroundColor: const Color(0xFF153D38),
  borderRadius: BorderRadius.circular(18),
);

final toastController = ToastifyController(theme: toastTheme);
```

To announce meaningful updates to assistive technology, supply a concise
`semanticLabel`. Live region announcements are enabled by default and can be
disabled for nonessential notifications. `ToastPosition` also includes
`topLeft`, `topRight`, `bottomLeft`, `bottomRight`, and `center` presets:

```dart
toastController.show(
  title: 'Payment received',
  message: 'Your receipt is ready to view.',
  semanticLabel: 'Payment received. Your receipt is ready to view.',
  position: ToastPosition.topRight,
);
```


---

## 💡 Example Usage

### App-level controller (v2.0)

Mount a `ToastifyHost` once in `MaterialApp.builder`, then show or dismiss
notifications through its controller without passing a page `BuildContext`:

```dart
final toastController = ToastifyController();

MaterialApp(
  builder: (context, child) => ToastifyHost(
    controller: toastController,
    child: child ?? const SizedBox.shrink(),
  ),
  home: const HomePage(),
);

// From callbacks or app services:
toastController.show(
  title: 'Saved',
  message: 'Your changes were saved.',
  type: ToastType.success,
);
```

By default, a controller shows up to three of its toasts at once and queues
additional notifications until a visible toast is dismissed. Configure the
limit and overflow behavior when creating the controller:

```dart
final toastController = ToastifyController(
  maxVisibleToasts: 1,
  queuePolicy: ToastQueuePolicy.replaceOldest,
);
```

`ToastQueuePolicy` supports `queue`, `dropNewest`, and `replaceOldest`. The
controller also provides `dismissById`, `dismissFirst`, `dismissLast`, and
`dismissAll`.

The [example app](example/README.md) includes a runnable queue demo and shows
the app-level host integration:

![The controller queue showing upload notifications one at a time](display/demos/queue_controller.gif)

```dart
import 'package:flutter/material.dart';
import 'package:my_toastify/my_toastify.dart';

void main() {
  runApp(const ToastifyDemo());
}

class ToastifyDemo extends StatelessWidget {
  const ToastifyDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Toastify Example')),
        body: Center(
          child: ElevatedButton(
            onPressed: () {
              Toastify.show(
                context,
                title: 'Success',
                message: 'Profile updated successfully!',
                type: ToastType.success,
                position: ToastPosition.top,
                style: ToastStyle.banner,
              );
            },
            child: const Text('Show Toast'),
          ),
        ),
      ),
    );
  }
}
```

### ⏳ Countdown and pause

Show the remaining display time, and let users pause it by hovering (desktop/web)
or pressing and holding (touch):

```dart
Toastify.show(
  context,
  message: 'You can pause this countdown.',
  duration: const Duration(seconds: 5),
  showProgressBar: true,
);
```

### ✨ Minimal style

Use a compact card that follows the app's light or dark theme. The icon and
countdown use the toast type's accent color. The card defaults to a 420-pixel
maximum width; set `maxWidth` to change it.

```dart
Toastify.show(
  context,
  title: 'Saved',
  message: 'Your changes are ready.',
  type: ToastType.success,
  style: ToastStyle.minimal,
  showProgressBar: true,
);
```

---

## ⚙️ Advanced Usage Examples

### ✅ With Leading Icon

```dart
Toastify.show(
  context,
  title: 'Upload Complete',
  message: 'Your photo has been uploaded successfully.',
  type: ToastType.success,
  position: ToastPosition.bottom,
  style: ToastStyle.snackBar,
  leading: const Icon(Icons.check_circle, color: Colors.white),
);
```

---

### 🌫️ With Shadow

```dart
Toastify.show(
  context,
  title: 'File Saved',
  message: 'Document saved to local storage.',
  type: ToastType.success,
  position: ToastPosition.bottom,
  style: ToastStyle.snackBar,
  boxShadow: [
    BoxShadow(
      color: Colors.black.withOpacity(0.3),
      blurRadius: 10,
      offset: const Offset(0, 4),
    ),
  ],
);
```

---

### 🪄 With Action Button

```dart
Toastify.show(
  context,
  title: 'Undo Action',
  message: 'File deleted successfully.',
  type: ToastType.success,
  position: ToastPosition.bottom,
  style: ToastStyle.snackBar,
  action: TextButton(
    onPressed: () {
      debugPrint('Undo pressed');
    },
    child: const Text('Undo', style: TextStyle(color: Colors.white)),
  ),
);
```

---

### 💬 Without Title

```dart
Toastify.show(
  context,
  message: 'Settings have been updated.',
  type: ToastType.info,
  position: ToastPosition.bottom,
  style: ToastStyle.snackBar,
);
```

---

### 🔔 With onDismiss Callback

```dart
Toastify.show(
  context,
  title: 'Info',
  message: 'This toast will print when dismissed.',
  type: ToastType.info,
  onDismiss: () {
    debugPrint('Toast was dismissed!');
  },
);
```

`onDismiss` isn't called when your own code dismisses the toast. Use
`onDismissWithReason` to hear about every dismissal and what caused it:

```dart
Toastify.show(
  context,
  message: 'Message deleted.',
  onDismissWithReason: (reason) {
    debugPrint('Toast was dismissed: ${reason.name}');
  },
);
```

The reason is one of `timeout`, `tap`, `swipe`, `replaced`, or `programmatic`.
Both callbacks run after the toast has left the screen, and neither is called for
queued toasts that were never shown.

---

### ⏹️ Non-Auto-Dismiss Toast with Action and dismissById

```dart
late final String toastId;
toastId = Toastify.show(
    context,
    title: 'Upload File',
    message: 'Uploading in progress...',
    type: ToastType.info,
    position: ToastPosition.bottom,
    style: ToastStyle.snackBar,
    isAutoDismissible: false,
    action: TextButton(
        onPressed: () {
            Toastify.dismissById(toastId);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Upload canceled")),
            );
        },
        child: const Text('CANCEL', style: TextStyle(color: Colors.white)),
    ),
);
```

---

### 🌐 Half-width bottom-right banner on web

```dart
Toastify.show(
  context,
  title: 'Web Layout',
  message: 'Half-width banner pinned to the bottom-right on web.',
  type: ToastType.info,
  position: ToastPosition.bottom,
  style: ToastStyle.banner,
  widthFactor: kIsWeb ? 0.5 : null,
  horizontalAlignment: kIsWeb
      ? ToastHorizontalAlignment.end
      : ToastHorizontalAlignment.stretch,
);
```

---

### 🎞️ Animation Control Examples (v1.1.0)
### Smooth Fade Animation

```dart
Toastify.show(
    context,
    title: "Smooth Animation",
    message: "Custom fade-in and fade-out animation.",
    type: ToastType.success,
    appearCurve: Curves.easeOut,
    dismissCurve: Curves.easeIn,
    animationDuration: const Duration(milliseconds: 300),
);
```

### Bounce-In Entrance

```dart
Toastify.show(
    context,
    title: "Bounce In",
    message: "This toast uses a bounce entrance.",
    type: ToastType.info,
    appearCurve: Curves.bounceOut,
    dismissCurve: Curves.easeInExpo,
    animationDuration: const Duration(milliseconds: 450),
);
```

---
## ❤️ Author
Created by **Thant Zin**

* GitHub Home: [https://github.com/tz-thantzin](https://github.com/tz-thantzin)
* Repository: [https://github.com/tz-thantzin/my_toastify](https://github.com/tz-thantzin/my_toastify)

Copyright (©️) 2025 __Thant Zin__
