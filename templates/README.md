# Start a Native UI app

Generate an independent app, edit its Dart code and commit it to your own
repository. Each project includes a volume panel, a host entry point, an
interaction test and a README. There are no workspace paths, dependency
overrides or gallery imports. The generator needs only the Dart SDK. Git
and network access are needed to fetch dependencies on the first run.

| Template | What runs | Prerequisites |
| --- | --- | --- |
| [zero](#macos-with-zero) | AppKit window with Yoga layout | Apple Silicon, macOS 14+, Xcode 26+, Python 3, Dart 3.13+ |
| [web](#browser-with-dom-controls) | DOM controls with Yoga layout | Dart 3.14.x, Chrome for tests |
| [flutter_material](#flutter) | Flutter layout and Material controls | Flutter 3.47+ with Dart 3.13+, Chrome |
| [flutter_cupertino](#flutter) | Flutter layout and Cupertino controls | Same Flutter toolchain |

Use Dart 3.x. The Flutter projects include a web runner. Zero currently
hosts macOS windows. [UIKit bindings](../packages/native_ui_uikit) require
an existing iOS host.

## Generate a project

```sh
git clone https://github.com/hippolabs-org/dart-native-ui.git
cd dart-native-ui
dart tool/create.dart --help
```

Choose one recipe below, starting in the checkout. The last argument is a
**new directory** whose name becomes the Dart package name. Use lowercase
letters, digits and underscores, starting with a letter. The generator
refuses to overwrite a directory. No workspace `pub get` is needed.

### macOS with Zero

```sh
dart tool/create.dart zero ../audio_settings
cd ../audio_settings
dart pub get
dart run bin/main.dart --debug
```

The first launch downloads matching Flutter Zero artifacts and builds the
AppKit bridge and Yoga. Omit `--debug` for a local AOT run. To check the
controls separately, run `dart run bin/smoke.dart` in a desktop session.
It opens a window, activates both buttons, checks the meter and closes.

### Browser with DOM controls

```sh
dart tool/create.dart web ../audio_web
cd ../audio_web
dart pub get
dart run webdev serve --web-hot-reload
```

Open [localhost:8080](http://localhost:8080/). Use `web:8081` as the last
argument to change the port. The app uses `WebTheme.styled`. Change it to
`WebTheme.browser` in `web/main.dart` for browser-drawn inputs. Run
`dart test -p chrome` to check the DOM. See the generated README for a
static build and [the web backend](../packages/native_ui_web) for theming.

### Flutter

Choose one command to create `../audio_flutter`.

```sh
dart tool/create.dart flutter_material ../audio_flutter
# Or
dart tool/create.dart flutter_cupertino ../audio_flutter
```

Then run

```sh
cd ../audio_flutter
flutter pub get
flutter test
flutter run -d chrome
```

Each app installs only the selected renderer and uses Flutter layout without
Yoga. Run `flutter build web --release` for a production web build. To
reuse an existing Flutter shell, copy `lib/volume.dart`, merge the relevant
dependencies and place the `NativeUiHost` from `lib/main.dart` in a bounded
area. See [renderer selection](../packages/native_ui_flutter#choose-a-renderer).

## Make the app yours

1. Drag the slider. The percentage and progress bar read the same signal.
   **Quiet** sets it to 25% and **Reset** returns it to 65%.
2. Change “Output level” in `lib/volume.dart`. Save in Zero debug mode or
   the experimental web reload server. In Flutter press `r`. The label
   should change while the current level stays put.
3. Edit the callbacks in `_Panel.build` to add another preset. Update the
   corresponding test in `bin/smoke.dart` or `test/volume_test.dart`.
4. To share the panel across targets, move `lib/volume.dart` into a Dart
   package depending on [native_ui_signals](../packages/native_ui_signals).
   Keep window setup, HTML and Flutter app shells in the host projects.

The host creates one `Volume` instance and passes its named `build` method
to the runtime. State lives outside the view tree. Creating the model
inside the builder resets it on rebuild. Keep native view references local
to each build. Use stable keys for editable controls and restart after
changing startup code or dependencies.

## Use fewer packages

The samples opt into components and signals. To use plain Dart callbacks,
replace the panel with a builder accepting `NativeElement root` and remove
`native_ui_signals` from your app. The [minimal Zero app](../packages/native_ui_zero#standalone-app)
shows the complete setup. For local `setState` and a component tree, use
[native_ui_components](../packages/native_ui_components) directly.

## Dependencies and troubleshooting

- All Native UI Git dependencies share the revision in [create.dart](../tool/create.dart).
  Commit your app's `pubspec.lock`. To upgrade, change every Native UI
  `ref` together, run the matching `pub get` and rerun the interaction test.
  The original checkout can be moved or removed after generation.
- If the solver reports conflicting sources, check for a mixture of local
  paths and Git URLs, or different Git revisions across packages.
- If a browser panel is blank, check the width and height of `#app` in
  `web/index.html` and serve the app over HTTP. Opening the source HTML
  directly skips compilation.
- If the first Zero launch fails, check `xcodebuild -version`, `python3 --version`
  and network access. The [Zero guide](../packages/native_ui_zero#hot-reload)
  describes which edits require restarting.

For the full control catalog, launch the [separate gallery](../examples/gallery).

## Verify the templates

From the checkout run `tool/test_templates.sh` to resolve the local Zero
host in isolation, generate all four apps in a temporary directory, analyze
them and run their interaction tests. The full check requires the tools in
the table above and a Mac desktop session. Pass individual names, for
example `tool/test_templates.sh web flutter_material`, to limit the app tests.
