/// Runs a native_ui tree on the AppKit thread using Flutter Zero.
library;

import 'dart:async';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';

import 'package:native_ui/native_ui.dart';
import 'package:native_ui_appkit/native_ui_appkit.dart' show AppKitWindow, AppleView;

export 'package:native_ui/native_ui.dart';

/// The native window remains alive until the user closes it or [close] is called.
final class ZeroWindow {
  ZeroWindow._(this.root);
  final NativeElement root;
  final _closed = Completer<void>();
  late final AppKitWindow _window;

  void setMinimumSize(double width, double height) => _window.setMinimumSize(width, height);

  void resize(double width, double height) => _window.resize(width, height);

  void close() {
    if (!_closed.isCompleted) _closed.complete();
  }
}

/// From dart run, rebuilds this entry point for Zero. Inside Zero, creates
/// a native window and owns the entire tree until the window closes.
Future<void> runNativeUi({
  String title = 'Native UI',
  double width = 460,
  double height = 280,
  Sidebar? sidebar,
  required void Function(NativeElement root) build,
  FutureOr<void> Function(ZeroWindow window)? onReady,
}) async {
  if (!Platform.isMacOS) throw UnsupportedError('The Zero host requires macOS');
  final process = DynamicLibrary.process();
  if (!process.providesSymbol('NativeUIFinish')) {
    await _launch();
    return;
  }
  final finish = process.lookupFunction<Void Function(Int), void Function(int)>('NativeUIFinish');
  var status = 1;
  try {
    await Yoga.initialize();
    final root = NativeElement.root();
    final session = ZeroWindow._(root);
    try {
      build(root);
      root.layout(width: width, height: height);
      session._window = AppKitWindow(
        root: root.view as AppleView,
        title: title,
        sidebar: sidebar,
        width: width,
        height: height,
        onResize: (w, h) => root.layout(width: w, height: h),
        onClose: session.close,
      );
      try {
        await onReady?.call(session);
        await session._closed.future;
      } finally {
        session._window.dispose();
      }
    } finally {
      root.dispose();
    }
    status = 0;
  } catch (error, stack) {
    stderr.writeln('$error\n$stack');
  } finally {
    finish(status);
  }
}

Future<void> _launch() async {
  final library = await Isolate.resolvePackageUri(
    Uri.parse('package:native_ui_zero/native_ui_zero.dart'),
  );
  final config = await Isolate.packageConfig;
  if (library == null || config == null || Platform.script.scheme != 'file') {
    throw StateError('Start this entry point with dart run from a package');
  }
  const flag = '--delete_temp_dir_on_shutdown=';
  final temporary = Platform.executableArguments
      .where((arg) => arg.startsWith(flag))
      .map((arg) => File('${arg.substring(flag.length)}/native_assets.yaml'))
      .where((file) => file.existsSync())
      .firstOrNull;
  final manifest = temporary ?? File.fromUri(config.resolve('native_assets.yaml'));
  final child = await Process.start('python3', [
    '-B',
    library.resolve('../tool/launch.py').toFilePath(),
    Platform.script.toFilePath(),
    config.toFilePath(),
    manifest.absolute.path,
  ], mode: ProcessStartMode.inheritStdio);
  exitCode = await child.exitCode;
}
