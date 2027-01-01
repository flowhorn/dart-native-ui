/// Runs a native_ui tree on the AppKit thread using Flutter Zero.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';

import 'package:native_ui/native_ui.dart';
import 'package:native_ui_appkit/native_ui_appkit.dart' show AppKitWindow, AppleView;

export 'package:native_ui/native_ui.dart';

/// The native window remains alive until the user closes it or [close] is called.
final class ZeroWindow {
  ZeroWindow._(this._root);
  NativeElement _root;
  NativeElement get root => _root;

  void _reassemble(void Function(NativeElement) build) {
    if (_closed.isCompleted) throw StateError('Window closed');
    final old = _root;
    final next = old.rebuilt(build);
    _root = next;
    try {
      final editing = _window.editingView;
      AppleView? focus;
      if (editing != nullptr) {
        final entry = old.keyedControls.entries
            .where((item) => (item.value.view as AppleView).handle == editing)
            .firstOrNull;
        if (entry != null) {
          final match = next.keyedControls[entry.key];
          if (match != null && match.spec.runtimeType == entry.value.spec.runtimeType) {
            focus = match.view as AppleView;
          }
        }
      }
      _window.replaceRoot(old.view as AppleView, next.view as AppleView, focus: focus);
    } catch (_) {
      _root = old;
      next.dispose();
      rethrow;
    }
    old.dispose();
  }

  Future<void> _enableReload(void Function(NativeElement) build) async {
    developer.registerExtension('ext.flutter.reassemble', (_, _) async {
      try {
        _reassemble(build);
      } catch (error, stack) {
        stderr.writeln('$error\n$stack');
        return developer.ServiceExtensionResponse.error(
          developer.ServiceExtensionResponse.extensionError,
          error.toString(),
        );
      }
      return developer.ServiceExtensionResponse.result('{"type":"Success"}');
    });
    final path = Platform.environment['NATIVE_UI_SERVICE'];
    if (path != null) {
      final uri = (await developer.Service.getInfo()).serverUri;
      final id = developer.Service.getIsolateId(Isolate.current);
      if (uri == null || id == null) throw StateError('Zero VM service unavailable');
      File('$path.tmp').writeAsStringSync('$uri\n$id');
      File('$path.tmp').renameSync(path);
    }
  }

  final _closed = Completer<void>();
  late final AppKitWindow _window;

  void setMinimumSize(double width, double height) => _window.setMinimumSize(width, height);

  void resize(double width, double height) => _window.resize(width, height);

  /// Whether the window was closed. Check it in a draw loop started from
  /// `onReady`, as the tree stays alive until `onReady` returns.
  bool get isClosed => _closed.isCompleted;

  void close() {
    if (!_closed.isCompleted) _closed.complete();
  }
}

/// Location of a file or folder bundled by `resources` of [runNativeUi].
Uri resource(String path) {
  _checkResource(path);
  return File(Platform.resolvedExecutable).uri.resolve('../Resources/').resolveUri(Uri(path: path));
}

void _checkResource(String path) {
  final parts = path.split('/');
  if (parts.any((part) => part.isEmpty || part == '.' || part == '..')) {
    throw ArgumentError.value(path, 'path', 'Expected a relative path inside the app');
  }
}

/// From dart run, rebuilds this entry point for Zero. Inside Zero, creates
/// a native window and owns the entire tree until the window closes.
///
/// Set [debug] to reload imported Dart sources on save. Pass a named function
/// or method for [build]. Each reload calls that builder with a fresh root.
/// Provide a stable key to [NativeElement.control] to restore edited values.
/// [onReady] runs once per window.
///
/// [resources] lists files and folders to copy into the app, such as shaders.
/// Use `assets` for the folder next to the app's pubspec and
/// `packages/name/assets` for one in a dependency. Read them with [resource].
Future<void> runNativeUi({
  String title = 'Native UI',
  double width = 460,
  double height = 280,
  Sidebar? sidebar,
  bool debug = const bool.fromEnvironment('native_ui.debug'),
  List<String> resources = const [],
  required void Function(NativeElement root) build,
  FutureOr<void> Function(ZeroWindow window)? onReady,
}) async {
  if (!Platform.isMacOS) throw UnsupportedError('The Zero host requires macOS');
  final process = DynamicLibrary.process();
  if (!process.providesSymbol('NativeUIFinish')) {
    await _launch(debug, resources);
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
        onResize: (w, h) => session.root.layout(width: w, height: h),
        onClose: session.close,
      );
      try {
        if (!const bool.fromEnvironment('dart.vm.product')) {
          await session._enableReload(build);
        }
        await onReady?.call(session);
        await session._closed.future;
      } finally {
        session._window.dispose();
      }
    } finally {
      session.root.dispose();
    }
    status = 0;
  } catch (error, stack) {
    stderr.writeln('$error\n$stack');
  } finally {
    finish(status);
  }
}

Future<void> _launch(bool debug, List<String> resources) async {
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
  final sources = {
    for (final path in resources) path: await _resourceSource(path, config.resolve('../')),
  };
  final child = await Process.start('python3', [
    '-B',
    library.resolve('../tool/launch.py').toFilePath(),
    Platform.script.toFilePath(),
    config.toFilePath(),
    manifest.absolute.path,
    if (debug) '--debug',
    '--resources=${jsonEncode(sources)}',
  ], mode: ProcessStartMode.inheritStdio);
  exitCode = await child.exitCode;
}

Future<String> _resourceSource(String path, Uri app) async {
  _checkResource(path);
  final parts = path.split('/');
  var base = app;
  if (parts.length > 2 && parts.first == 'packages') {
    final library = await Isolate.resolvePackageUri(Uri.parse('package:${parts[1]}/'));
    if (library == null) throw ArgumentError.value(path, 'resources', 'Unknown package');
    base = library.resolve('../');
    parts.removeRange(0, 2);
  }
  final source = base.resolveUri(Uri(pathSegments: parts)).toFilePath();
  if (FileSystemEntity.typeSync(source) == .notFound) {
    throw ArgumentError.value(path, 'resources', 'Not found at $source');
  }
  return source;
}
