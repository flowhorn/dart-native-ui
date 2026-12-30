# native_ui_flutter_cupertino

Render a shared `native_ui` builder with [`cupertino_ui`](https://pub.dev/packages/cupertino_ui).
Use Flutter 3.47 or newer with Dart 3.13 or newer. From a Flutter app
next to the `dart-native-ui` checkout, add the following dependencies.

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_ui: ^1.1.8
  native_ui_flutter:
    path: ../dart-native-ui/packages/native_ui_flutter
  native_ui_flutter_cupertino:
    path: ../dart-native-ui/packages/native_ui_flutter_cupertino
```

The renderer uses `cupertino_icons` for symbols. It can run with a
`CupertinoApp` and has no dependency on Material or the gallery.

```dart
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:native_ui_flutter/native_ui_flutter.dart' as ui;
import 'package:native_ui_flutter_cupertino/native_ui_flutter_cupertino.dart';

void main() => runApp(
  CupertinoApp(
    home: CupertinoPageScaffold(
      child: ui.NativeUiHost(renderer: const CupertinoRenderer(), build: settings),
    ),
  ),
);

void settings(ui.NativeElement root) {
  root.style.gap = 12;
  final status = root.label('Notifications off');
  final toggle = root.control(
    ui.Toggle(onChanged: (v) => status.text = v ? 'Notifications on' : 'Notifications off'),
    key: 'notifications',
  );
  if (toggle.value) status.text = 'Notifications on';
}
```

Give the host bounded constraints. Flutter lays out the shared tree and
measures its widgets directly. See the [host guide](../native_ui_flutter)
for renderer switching, hot reload and custom renderers.
