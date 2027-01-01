# native_ui_gallery

One Dart builder supplies the controls, navigation, sample data and SDK
index for the Flutter, AppKit and browser galleries. The [gallery](lib/src/gallery.dart) uses
`native_ui_signals`, which exports the `native_ui_components` widgets.
Host code supplies the styling and layout engine. The gallery works without
a Flutter or Yoga dependency of its own.

Use `Gallery().build` with a retained host. Keep one gallery instance per
host. The builder registers responsive styles directly on the root. See the
[Flutter example](../native_ui_flutter/example/lib/main.dart) and the
[Zero and DOM adapter](../native_ui_zero/lib/src/gallery/gallery.dart).

The gallery model owns the signals across hot reloads. A slider edit updates
its percentage, progress bar and footer through small subscriptions. Changing
a page preserves the controls on hidden pages. Reset batches the input
defaults and leaves the current page and naming convention intact.

See [the SDK browser](lib/src/gallery_extras.dart) for computed filtering
and selection, and [the controls page](lib/src/gallery.dart) for typed
widgets, custom `NativeControl` factories and host decoration via `onMount`.
