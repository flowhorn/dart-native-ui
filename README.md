# Native UI for Dart

Build a tree of AppKit, UIKit, browser DOM or Flutter controls in Dart.
Flutter lays out its widgets with Flutter constraints, Flex and Wrap.
AppKit, UIKit and the DOM use [Yoga](https://github.com/flowhorn/dart-yoga).
All hosts share the same builder, style API and input callbacks.

## Start a project

Use the [standalone app guide](templates) to choose between **Zero for macOS**,
**DOM for web**, **Flutter Material** and **Flutter Cupertino**. For example,
on Apple Silicon macOS 14+ with Xcode 26+, Python 3 and Dart 3.13+ installed, run

```sh
git clone https://github.com/flowhorn/dart-native-ui.git
cd dart-native-ui
dart tool/create.dart zero ../audio_settings
cd ../audio_settings
dart pub get
dart run bin/main.dart --debug
```

The generated app includes a working panel, tests and a README. It uses
pinned Git dependencies and can live in its own repository. Components
and signals are explicit app dependencies via `native_ui_signals`. The
[plain Dart Zero example](packages/native_ui_zero#standalone-app) needs
only the host. The [gallery](examples/gallery) is a separate example.

## Build with components

Use [native_ui_components](packages/native_ui_components) for a Flutter-style
widget tree with local `setState`. Add [native_ui_signals](packages/native_ui_signals)
for fine-grained reactive updates. Both packages work in pure Dart.

```dart
import 'package:native_ui_signals/native_ui_signals.dart';

final volume = signal(0.65);

class Volume extends Component {
  const Volume({super.key});

  @override
  Widget build(BuildContext context) => Column(
    padding: 24,
    gap: 12,
    children: [
      SignalText(() => 'Volume ${(volume.value * 100).round()}%'),
      SignalSlider(volume),
      SignalProgressBar(volume),
      Button('Reset', onPressed: () => volume.value = 0.65),
    ],
  );
}

void buildVolume(NativeElement root) => const Volume().mount(root);
```

Pass `buildVolume` to your host's `build` callback. On macOS, run
`dart run examples/components/bin/main.dart --debug` after `dart pub get`
to try [the example with presets and mute](examples/components/lib/volume.dart).

## Try the same gallery in a browser

From the repository root with Dart 3.14 installed, run

```sh
dart pub get
tool/run_web.sh --debug
```

Open [localhost:8080](http://127.0.0.1:8080/). Use `PORT=8474 tool/run_web.sh --debug`
to change the port. The [web entry point](examples/gallery/web/main.dart)
uses the same [gallery](packages/native_ui_gallery/lib/src/gallery.dart), controls,
callbacks and samples as the Zero app. Select **DOM** under **Names** to inspect
the HTML equivalents. Under **Control style**, switch between **Browser**
and **Styled**. Existing elements keep their values and selection. The
gallery navigation stays styled. [WebTheme](packages/native_ui_web#themes)
also supports application CSS. Yoga lays out the tree in the browser.

### Web hot reload

Move the slider, open **Fields** and type a name. Change the heading
`Contact and account` in [gallery.dart](packages/native_ui_gallery/lib/src/gallery.dart)
and save. The heading updates in the open tab. The gallery keeps its page,
navigation stack, tabs, slider position, text, focus and selection.
The footer shows **Hot reloaded**. Compile errors leave the last build
running. Fix the source and save again.

Debug mode uses the experimental `webdev serve --web-hot-reload` mode.
Dart's development compiler patches libraries in memory. The host watches
the compiler's reload generation and calls `WebHost.reassemble()` once the
new code is linked. The builder runs again, with edited values restored by
key just as in Zero. The new DOM tree replaces the previous one only after
a successful build and layout. Changes to your own model are not rolled back.
Reload the tab for changes to startup code, HTML or CSS. Restart the server
after dependency changes. A full page refresh clears in-memory state.

For a static build run `tool/build_web.sh`. This compiles Dart to JavaScript
with Yoga's bundled web module in `build/gallery`. Run `tool/run_web.sh` without
flags to build and serve those files with Python 3.

## Try the same gallery in Flutter

```sh
cd packages/native_ui_flutter/example
flutter pub get
flutter run -d chrome
# Or on a Mac
flutter run -d macos
```

Switch between **Material** and **Cupertino** in the sidebar or the compact
header. The gallery keeps your current page, navigation stack and edits as
you compare controls. The **Names** selector changes the API labels independently.

The [Flutter host](packages/native_ui_flutter) accepts a shared Dart
builder. Pick [Material](packages/native_ui_flutter_material) or
[Cupertino](packages/native_ui_flutter_cupertino) independently, or supply your own renderer.
The [gallery](packages/native_ui_flutter/example/lib/renderer.dart) uses both and
adds its own panel and label styling. Flutter packages resolve separately from the Dart workspace.

## Try it on macOS

Use an Apple Silicon Mac with macOS 14+, Xcode 26 or newer selected, Python 3 and Dart
3.13 or later in the 3.x series. From the repository root, run

```sh
dart pub get
dart run examples/gallery/bin/main.dart --debug
```

The [gallery](packages/native_ui_gallery/lib/src/gallery.dart) demonstrates 43 shared
controls and field variants. All seven pages share a component tree API
and use signals for live updates. Try **Actions** for button styles and capacity,
**Lists & dates** for the calendar, or **AutoFill** for 18 contact and address
hints. **Navigation** keeps per-tab notes and a page stack. **Names** compares
Dart, AppKit and UIKit spellings. The Mac always renders AppKit controls.

**SDK browser** searches 55 AppKit and 46 UIKit view types indexed from the
generated bindings. It shows each class's superclass, SDK import and an
example of attaching a detached view. The index is a reference. Some types
need a controller or special construction, and some are deprecated.

### Try hot reload

Write a note in the Saved tab. Change the subtitle in
[gallery_samples.dart](packages/native_ui_gallery/lib/src/gallery_samples.dart)
and save it. The debug host incrementally compiles imported Dart files and
rebuilds the view tree in the same window. Edits, the selected page, stack
depth, focus and text selection survive in the gallery. If a build fails,
fix the source and save again.

For any Zero entrypoint use `dart run -Dnative_ui.debug=true bin/main.dart`
or pass `debug: true` to `runNativeUi`. Use a named builder and stable keys
for inputs. See [reload behavior and limitations](packages/native_ui_zero/README.md#hot-reload).
Omit the debug flag for an AOT release build.

The first run compiles Yoga and the AppKit bridge and caches checksum-pinned
[Flutter Zero](https://github.com/knopp/flutter_zero) artifacts under
`.dart_tool/native_ui_zero`. Debug and release use separate downloads.
The launcher uses the installed Dart SDK for build hooks and matched Zero
tools for compilation. It leaves the installed SDK unchanged.

## Pick a package

| Package | Use it for |
| --- | --- |
| [native_ui_appkit](packages/native_ui_appkit) | macOS views, buttons, labels, windows, a [Metal view](packages/native_ui_appkit#draw-with-metal) and raw AppKit bindings |
| [native_ui_uikit](packages/native_ui_uikit) | iOS views, buttons, labels and raw UIKit bindings in an existing host |
| [native_ui_flutter](packages/native_ui_flutter) | Flutter widget host with a pluggable renderer |
| [native_ui_flutter_material](packages/native_ui_flutter_material) | MaterialRenderer using material_ui |
| [native_ui_flutter_cupertino](packages/native_ui_flutter_cupertino) | CupertinoRenderer using cupertino_ui |
| [native_ui_web](packages/native_ui_web) | Standalone DOM controls, including typed inputs, lists and buttons |
| [native_ui_components](packages/native_ui_components) | Declarative widgets, keyed reconciliation, local state and responsive builders |
| [native_ui_signals](packages/native_ui_signals) | Optional signal bindings, computed values and scoped Watch builders |
| [native_ui_core](packages/native_ui_core) | Shared tree, controls, layout contracts and Apple view ownership |
| [native_ui_eval](packages/native_ui_eval) | Layout and on-screen benchmarks against Flutter, AppKit and SwiftUI |
| [native_ui_yoga](packages/native_ui_yoga) | Yoga layout for native and DOM views |
| [native_ui_gallery](packages/native_ui_gallery) | The shared Dart gallery builder and its sample data |
| [native_ui](packages/native_ui) | Runtime backend selection, a retained tree and Yoga layout |
| [native_ui_zero](packages/native_ui_zero) | A single-window Flutter Zero host for macOS that re-exports `native_ui` |
| [native_ui_appkit_sdk](packages/native_ui_appkit_sdk) | Optional generated AppKit types such as `NSLevelIndicator` and `NSColorWell` |
| [native_ui_uikit_sdk](packages/native_ui_uikit_sdk) | Optional generated UIKit types such as `UIPageControl` and `UICollectionView` |

Add the package you need as a Git dependency. Change both the key and the
last path component to select another package. Use the same Git URL and
revision for every Native UI dependency. Add `native_ui_signals` alongside
the host to use the component example above.

```yaml
dependencies:
  native_ui_zero:
    git:
      url: https://github.com/flowhorn/dart-native-ui.git
      ref: f44b3d7e1266da68fba1366fb9e5c7512ac8c035
      path: packages/native_ui_zero
```

The platform packages depend on the small shared core. Each can be used
without the other backends, Yoga or Zero. When you depend on `native_ui`, the
native build hooks compile only the bridge for the target OS.

## Share layout code

Import `package:native_ui_core/tree.dart` in a shared builder. Both `native_ui`
and `native_ui_flutter` re-export these types. The host chooses the layout
engine, independently of the control renderer.

```dart
import 'package:native_ui_core/tree.dart';

void buildSettings(NativeElement root) {
  final row = root.container();
  row.style
    ..flexDirection = .row
    ..alignItems = .center
    ..gap = 12;
  row.label('Notifications').style.flexGrow = 1;
  row.control(const Toggle(), key: 'notifications');
}
```

The Flutter host, its renderers and its gallery have no Yoga dependency.
See [Flutter layout](packages/native_ui_flutter#layout) for sizing and
timing differences. On Apple and DOM hosts, `element.style.yoga` exposes
the underlying Yoga node for engine-specific styles.

## Mount in an existing web page

Give the host element a CSS width and height. In a browser entry point use

```dart
import 'package:native_ui/web.dart';
import 'package:web/web.dart' as dom;

Future<void> main() async {
  final host = await WebHost.mount(
    dom.document.getElementById('app') as dom.HTMLElement,
    debug: !const bool.fromEnvironment('dart.vm.product'),
    build: build,
  );
  // Keep host and call host.dispose() when removing this part of the page.
}

void build(NativeElement root) {
  root.style..gap = 12..setPadding(.all, 16);
  final bar = root.control(ProgressBar());
  final slider = root.control(
    Slider(onChanged: (value) => bar.value = value),
    key: 'volume',
  );
  bar.value = slider.value;
}
```

`WebHost` initializes Yoga, mounts DOM elements and tracks the host with
a ResizeObserver. `NativeElement.root()` picks the web backend automatically.
Browser builds exclude the Apple FFI imports. See [native_ui_web](packages/native_ui_web)
for standalone DOM usage and browser-specific behavior.

For hot reload in your own project add `webdev`, `build_runner` and
`build_web_compilers` as dev dependencies. Run
`dart run webdev serve --web-hot-reload` with a `web/main.dart` entry point.
Pass a named function or method as `build`. Give each editable control a
stable key unique to the host. A matching type with a still-valid edit
restores silently, so initialize any dependent readouts in the builder.
Keep longer-lived state outside the builder and use `host.root` to access
the current tree. The standalone DOM package doesn't need the debug tools.

## Build a window

Save this as `bin/main.dart` in a project with the dependency above. Run
`dart pub get` and `dart run bin/main.dart`.

```dart
import 'package:native_ui_zero/native_ui_zero.dart';

Future<void> main() => runNativeUi(title: 'Greeting', build: build);

void build(NativeElement root) {
  root.style
    ..alignItems = .center
    ..justifyContent = .center
    ..gap = 12;
  final name = root.control(const TextField(placeholder: 'Name'), key: 'name');
  final greeting = root.label('Hello', fontSize: 24);
  root.button('Greet', onPressed: () => greeting.text = 'Hello ${name.value}!');
}
```

The entry point runs first in the CLI and again inside Zero. Put one-time
window initialization in `onReady`. Zero owns the tree, handles resizes
and disposes the controls on close.

## Use shared controls

Pass a typed description to `root.control`. Read and set the returned
element’s `value` to access native state. Programmatic updates do not send a
new event. A standalone backend uses the same descriptions with
`AppKit().control(...)` or `UIKit().control(...)`.

```dart
final bar = root.control(ProgressBar(value: 0.65));
final percent = root.label('65%')..style.width = 52;
root.control(Slider(
  value: 0.65,
  onChanged: (value) {
    bar.value = value;
    percent.text = '${(value * 100).round()}%';
  },
));
```

AppKit and UIKit deliver `onChanged` and `onPressed` synchronously, including
during a drag. AppKit also delivers window resize and close events synchronously.
Use a Dart engine whose main thread owns the UI isolate, such as Flutter Zero.
Registration fails if the VM cannot confirm ownership. Keep callbacks short
and allow for nested events. A button can run its handler before `activate()`
returns. Errors go to the Dart zone that registered the handler.

On macOS, the managed `ProgressBar` displays the latest value without
AppKit’s default fill animation. The activity spinner keeps its animation.

| Dart | AppKit | UIKit |
| --- | --- | --- |
| `TextField` | NSTextField | UITextField |
| `AutofillField` | NSTextField with NSTextContentType | UITextField with UITextContentType |
| `ComboBox` | NSComboBox | UITextField with UIMenu |
| `SelectableText` | Selectable NSTextField | Read-only UITextView |
| `ActionButton`, `IconButton` | NSButton | UIButton |
| `ToggleButton`, `DisclosureButton` | NSButton | UIButton |
| `MenuButton` | Pull-down NSPopUpButton | UIButton with UIMenu |
| `RadioGroup` | NSStackView with radio buttons | UIStackView with buttons |
| `ListBox` | NSTableView | UITableView |
| `Calendar` | Calendar NSDatePicker | Inline UIDatePicker |
| `DiscreteSlider` | NSSlider with ticks | UISlider with integer stops |
| `LevelIndicator` | NSLevelIndicator | UIProgressView with capacity colors |
| `UsernameField`, `EmailField`, `PhoneField`, `UrlField` | NSTextField | UITextField |
| `PostalCodeField`, `OneTimeCodeField` | NSTextField | UITextField |
| `IntegerField`, `DecimalField` | NSTextField + NSFormatter | UITextField + delegate |
| `TextArea` | NSTextView in NSScrollView | UITextView |
| `SecureField` | NSSecureTextField | UITextField with secure entry |
| `SearchField` | NSSearchField | UISearchBar |
| `SegmentedControl` | NSSegmentedControl | UISegmentedControl |
| `Picker` | NSPopUpButton | UIButton with UIMenu (iOS 14+) |
| `DatePicker`, `TimePicker`, `DateTimePicker` | NSDatePicker | UIDatePicker |
| `Checkbox` | NSButton | UIButton with checkmark states |
| `Rating` | NSLevelIndicator | UISegmentedControl |
| `ColorWell` | NSColorWell | UIColorWell (iOS 14+) |
| `PageControl` | NSSegmentedControl | UIPageControl |
| `NavigationBar` | NSStackView with title and optional Back button | UINavigationBar |
| `TabBar` | NSSegmentedControl | UITabBar |
| `Sidebar` | NSTableView source list | UITableView |
| `Toggle` | NSSwitch | UISwitch |
| `Stepper` | NSStepper | UIStepper |
| `Slider` | NSSlider | UISlider |
| `ProgressBar` | NSProgressIndicator | UIProgressView |
| `ActivityIndicator` | NSProgressIndicator | UIActivityIndicatorView |
| `SymbolImage` | NSImageView | UIImageView |

Specialized text fields supply native input hints. They keep values as
strings, including leading zeroes, partially typed numbers and decimal
separators. Validate completed values in your application. Ratings run
from 0 to 5, colors use opaque sRGB integers (`0xRRGGBB`), and page and
tab indices start at zero.

## Navigate and use glass

`NavigationStack` uses the host layout engine and the platform navigation bar.
Covered pages keep their native views and edits. Back and `pop()` dispose
the top page, while `popToRoot()` leaves only the first page.

```dart
final stack = NavigationStack(root);
stack.push('Library', (page) {
  page.button('Open notes', onPressed: () {
    stack.push('Notes', (detail) {
      detail.control(const TextArea());
    });
  });
});
```

The stack is managed in Dart. It does not install a UIKit navigation
controller or provide interactive swipe transitions. For tabbed content,
use `TabBar` and show the selected page in `onChanged`. The [gallery](packages/native_ui_gallery/lib/src/gallery.dart)
keeps each tab mounted and switches its display mode.

Pass `sidebar: Sidebar(['Home', 'Saved'], onChanged: selectPage)` to
`runNativeUi` or `AppKitWindow` for a collapsible AppKit split view with
a toolbar toggle. Yoga receives the detail pane's available size. The
standalone `Sidebar` control works on both platforms. On iOS your host
chooses where to mount the list and the detail view.

Use `final actions = root.glass(cornerRadius: 18);` like a container.
The system renders NSGlassEffectView on macOS 26+ and UIGlassEffect in
UIVisualEffectView on iOS 26+. Older systems use native blur. Build with
an Apple SDK that includes the OS 26 APIs.

## Choose native classes per platform

Import either SDK package or both. The SDKs are optional and have independent
build hooks. [The native names example](examples/native_names/bin/main.dart)
uses a shared segmented control with a platform-specific view.

```dart
import 'package:native_ui/native_ui.dart';
import 'package:native_ui_appkit_sdk/appkit.dart' as ns;
import 'package:native_ui_uikit_sdk/uikit.dart' as ui;

void addIndicator(NativeElement root) {
  switch (root.platform) {
    case ns.AppKit kit:
      final level = ns.NSLevelIndicator()..doubleValue = 1;
      root.mount(kit.view(level)).style.width = 200;
    case ui.UIKit kit:
      final pages = ui.UIPageControl()..numberOfPages = 5;
      root.mount(kit.view(pages)).style.width = 200;
    default:
      root.control(ProgressBar(value: 0.2));
  }
}
```

The wrapper retains a detached view independently of its Dart SDK reference.
Yoga treats the mounted view as a leaf. Give it explicit dimensions when it
has no intrinsic size. Keep delegates and callback targets alive as long as
the view uses them. To try the macOS branch, run

```sh
cd examples/native_names
dart pub get
dart run bin/main.dart
```

The generated libraries target the Objective-C interfaces, protocols and
enums exposed by the Xcode 27 umbrella headers. Swift-only APIs, standalone
C functions, globals and declarations unsupported by ffigen are outside this
coverage. Check availability before using newer methods. See
[SDK generation](tool/README.md) for regeneration and verification.

## Embed in an existing Apple application

Run on the platform main thread. A plain Dart CLI isolate cannot own native
controls. In your host, await `Yoga.initialize()`, create a `NativeElement.root()`,
populate it and call `root.layout(width: w, height: h)` on size changes.
The root selects macOS or iOS automatically. Supply `platform:` to inject your
own implementation. Import the corresponding backend to access
`(root.view as AppleView).handle` and attach that borrowed NSView or UIView to
the host. The iOS app supplies its own window and view controller.

- Set shared layout properties on `element.style`. Add children with `container()`,
  `label()` and `button()`. Label and button measurements use the native
  single-line intrinsic size.
- Changing `element.text` remeasures the control and relays out the tree.
  Call `root.relayout()` after a batch of style or structural edits.
- Detach and dispose the root when the host closes. Each element owns its
  children. Use the element API to change the tree and manage its lifetime.

## Responsive layout

Register a builder once on the root or a nested container. The host supplies
the available space on resize. Keep the controls and adjust their styles.

```dart
void build(NativeElement root) {
  root.layoutBuilder((context, constraints) {
    final panel = context.container(build: (panel) {
      panel.label('Notifications');
      panel.control(const Toggle(), key: 'notifications');
    });
    panel.style
      ..gap = 12
      ..flexDirection = constraints.maxWidth < 480 ? .column : .row;
  });
}
```

The [shared gallery](packages/native_ui_gallery/lib/src/gallery.dart) applies
the same API to existing panels. Flutter uses its own `LayoutBuilder` and
keeps unchanged widgets. Apple and browser hosts resolve styles with Yoga.
See the [layout contract](packages/native_ui_core/README.md#responsive-builders)
for local bounds and scrolling.

## Compare performance

Run `tool/eval.sh flutter` or `tool/eval.sh appkit` for a label column and
a responsive controls page. On Apple Silicon with macOS 15 or newer,
`tool/eval.sh all --release` compares direct Flutter, AppKit, SwiftUI and
Native UI, including deterministic scroll and animation steps. The
[evaluation package](packages/native_ui_eval) records raw samples, medians and
p95 for mounting, resizing, stacking panels and updating controls and text.
For gallery workloads, `components_to_native_ui` compares the component
tree and signals with the same page built using the retained API. Compare
each host with its own baseline.

Run `tool/eval.sh display` separately to measure visible gallery updates,
estimated missed frames, process CPU, physical footprint and synthetic
key-to-display latency at 60 and, on supported displays, 120 Hz. This runs
seven release processes in sequence, including standalone SwiftUI and
AppKit executables. See the [display test setup](packages/native_ui_eval#on-screen-gallery).

## Verify

```sh
dart format --output=none --set-exit-if-changed packages/native_ui{,_core,_appkit,_uikit,_web,_zero}
dart analyze
dart test
dart run examples/components/bin/smoke.dart
(cd packages/native_ui_signals && dart test -p chrome)
(cd packages/native_ui_web && dart test -p chrome test/dom_test.dart)
(cd packages/native_ui && dart test -p chrome test/web_host_test.dart)
(cd examples/gallery && dart test -p chrome test/web_gallery_test.dart)
tool/test_uikit.sh
tool/test_tracking.sh
python3 tool/test_hot_reload.py
dart run packages/native_ui_zero/test/navigation.dart
dart run packages/native_ui_zero/example/controls_smoke.dart
dart run packages/native_ui_zero/example/smoke.dart
```

The UIKit test uses Mac Catalyst to check measurements, value updates,
synchronous callbacks and disposal with simulated VM ownership and no UIApplication event loop.
The last five commands need a graphical Apple Silicon Mac. The reload test
introduces a syntax error and a failing builder, then verifies recovery and
draft retention in the same process. The tracking
test sends 101 AppKit slider actions in event tracking mode. After each
action it checks that Dart has already updated a label and a progress bar.
It also checks the bar’s Core Animation presentation layers after a value jump.
The control smoke test checks native sizes and value updates. The window
test clicks an AppKit button, verifies the updated label's native size,
resizes the window, checks the Yoga coordinates and exits.
