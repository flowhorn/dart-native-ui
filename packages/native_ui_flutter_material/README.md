# native_ui_flutter_material

Render a shared `native_ui` builder with [`material_ui`](https://pub.dev/packages/material_ui).
Use Flutter 3.47 or newer with Dart 3.13 or newer. From a Flutter app
next to the `dart-native-ui` checkout, add the following dependencies.

```yaml
dependencies:
  flutter:
    sdk: flutter
  material_ui: ^1.14.0
  native_ui_flutter:
    path: ../dart-native-ui/packages/native_ui_flutter
  native_ui_flutter_material:
    path: ../dart-native-ui/packages/native_ui_flutter_material
```

Set `uses-material-design: true` under `flutter` in the app manifest to bundle the Material icon font.
The upstream `material_ui` package depends on `cupertino_ui` internally.
You do not need the Cupertino renderer.

```dart
import 'package:material_ui/material_ui.dart';
import 'package:native_ui_flutter/native_ui_flutter.dart' as ui;
import 'package:native_ui_flutter_material/native_ui_flutter_material.dart';

void main() => runApp(
  MaterialApp(
    home: Scaffold(
      body: ui.NativeUiHost(renderer: const MaterialRenderer(), build: settings),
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

Give the host bounded constraints. Yoga positions the shared tree and
Flutter lays out the controls inside those bounds. See the [host guide](../native_ui_flutter)
for renderer switching, hot reload and custom renderers.
