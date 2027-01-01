import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:native_ui_appkit/native_ui_appkit.dart';
import 'package:native_ui_zero/native_ui_zero.dart'
    show NativeElement, ZeroWindow, resource, runNativeUi;

typedef Handle = Pointer<Void>;

void check(bool condition, String message) {
  if (!condition) throw StateError(message);
}

/// Exercises sizing, input, drawing, bundled files and disposal.
Future<void> main() {
  final pointers = <PointerInput>[], scrolls = <ScrollInput>[], drops = <DropInput>[];
  final keys = <KeyInput>[], sizes = <MetalViewSize>[];
  late NativeElement element;
  late MetalView metal;
  return runNativeUi(
    title: 'Metal view checks',
    width: 400,
    height: 300,
    resources: ['packages/native_ui_zero/example', 'packages/native_ui_zero/README.md'],
    build: (root) {
      root.label('Below is a Metal layer');
      (:element, :metal) = root.metalView(
        onResize: sizes.add,
        onPointer: pointers.add,
        onScroll: scrolls.add,
        onDrop: drops.add,
        onKey: (key) {
          keys.add(key);
          return true;
        },
      );
      element.style
        ..flexGrow = 1
        ..flexShrink = 1;
      check(metal.size == null, 'Size reported before the window exists');
    },
    onReady: (ZeroWindow window) async {
      final native = DynamicLibrary.open(Platform.environment['NUI_METAL_TEST']!);
      final send = native.lookupFunction<Void Function(Handle), void Function(Handle)>('sendInput');
      final present = native
          .lookupFunction<
            Bool Function(Handle, Pointer<Double>),
            bool Function(Handle, Pointer<Double>)
          >('present');

      void drawn() {
        final size = metal.size!;
        check(size.width == element.frame.width, '${size.width} wide, not ${element.frame}');
        check(size.height == element.frame.height, '${size.height} high, not ${element.frame}');
        using((arena) {
          final pixels = arena<Double>(2);
          check(present(metal.layer, pixels), 'Could not present a drawable');
          check(
            pixels[0] == (size.width * size.scale).round() &&
                pixels[1] == (size.height * size.scale).round(),
            'Drawable ${pixels[0]}×${pixels[1]} for $size',
          );
        });
      }

      drawn();
      final before = sizes.length;
      window.resize(520, 360);
      check(sizes.length == before + 1, 'Expected one resize, got ${sizes.length - before}');
      check(sizes.last.width == 520, 'Resized to ${sizes.last}');
      drawn();

      check(metal.focus(), 'Could not focus');
      send(metal.view.handle);
      check(
        pointers.map((p) => p.phase).join() == PointerPhase.values.join(),
        'Phases ${pointers.map((p) => p.phase)}',
      );
      final down = pointers.first;
      check((down.x - 20).abs() < 1 && (down.y - 30).abs() < 1, 'Down at ${down.x}, ${down.y}');
      check(down.shift && !down.command && down.clicks == 2 && down.button == 0, 'Down details');
      check(pointers[1].dx == 7 && pointers[1].dy == -4, 'Drag ${pointers[1].dx}');
      check(scrolls.single.dy == -3 && !scrolls.single.precise, 'Scroll ${scrolls.single.dy}');
      check(keys.single.characters == KeyInput.arrowUp && !keys.single.repeat, 'Key');
      check(drops.single.paths.join('|') == '/tmp/Zo 🌲.txt|/usr', 'Drop ${drops.single.paths}');

      check(File.fromUri(resource('packages/native_ui_zero/README.md')).existsSync(), 'File');
      check(
        File.fromUri(resource('packages/native_ui_zero/example/main.dart')).existsSync(),
        'Folder',
      );
      for (final path in ['../x', '/x', '', 'a//b']) {
        try {
          resource(path);
        } on ArgumentError {
          continue;
        }
        throw StateError('Accepted $path');
      }

      // A host may hold the view longer. It must not call back into Dart.
      final kept = AppKit().container();
      final loose = MetalView(onPointer: pointers.add);
      kept.add(loose.view);
      loose.dispose();
      final count = pointers.length;
      send(loose.view.handle);
      check(pointers.length == count, 'Input after dispose');
      loose.view.dispose();
      kept.dispose();
      element.dispose();
      check(metal.isDisposed, 'Element kept its Metal view');

      check(!window.isClosed, 'Closed early');
      window.close();
      check(window.isClosed, 'Not closed');
      print('Metal view sizing, drawing, input, resources and disposal passed.');
    },
  );
}
