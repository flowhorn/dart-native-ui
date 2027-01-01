part of '../native_ui_appkit.dart';

/// Size in logical points. The layer's drawable holds [scale] pixels per point.
typedef MetalViewSize = ({double width, double height, double scale});

/// Positions are logical points from the top left of the view.
sealed class MetalViewInput {
  MetalViewInput._(ffi.MetalEventData data)
    : x = data.x,
      y = data.y,
      shift = data.modifiers & 1 != 0,
      control = data.modifiers & 2 != 0,
      option = data.modifiers & 4 != 0,
      command = data.modifiers & 8 != 0;

  final double x, y;
  final bool shift, control, option, command;
}

enum PointerPhase { down, drag, up }

final class PointerInput extends MetalViewInput {
  PointerInput._(super.data, this.phase)
    : button = data.button,
      clicks = data.clicks,
      dx = data.dx,
      dy = data.dy,
      super._();

  final PointerPhase phase;

  /// 0 is the primary button, 1 the secondary and 2 the middle one.
  final int button;

  /// Consecutive clicks on down and up, 2 for a double click.
  final int clicks;

  /// Movement since the last event during a drag. Down is positive.
  final double dx, dy;
}

final class ScrollInput extends MetalViewInput {
  ScrollInput._(super.data)
    : dx = data.dx,
      dy = data.dy,
      precise = data.precise,
      began = data.began,
      super._();

  /// Points if [precise], as from a trackpad. Lines from a mouse wheel.
  /// Signs follow AppKit and the user's scroll direction setting.
  final double dx, dy;
  final bool precise;

  /// Whether a trackpad gesture starts here.
  final bool began;
}

final class MagnifyInput extends MetalViewInput {
  MagnifyInput._(super.data) : scale = data.scale, super._();

  /// Zoom factor since the last event. 1 means no change.
  final double scale;
}

final class KeyInput extends MetalViewInput {
  KeyInput._(super.data)
    : characters = data.text.toDartString(length: data.length),
      repeat = !data.began,
      super._();

  /// Characters without modifiers. Function keys use AppKit's private
  /// codes, such as [arrowUp].
  final String characters;
  final bool repeat;

  static const arrowUp = '\uF700', arrowDown = '\uF701';
  static const arrowLeft = '\uF702', arrowRight = '\uF703';
}

final class DropInput extends MetalViewInput {
  DropInput._(super.data)
    : paths = List.unmodifiable(
        data.text.toDartString(length: data.length).split('\u0000')..removeLast(),
      ),
      super._();

  /// Absolute paths of the dropped files and folders.
  final List<String> paths;
}

/// An AppKit view backed by a CAMetalLayer, for a renderer of your own.
///
/// The view keeps the layer's drawable size equal to its size in pixels. The
/// renderer sets the layer's device, draws and presents. Callbacks run
/// synchronously on the main thread. Input without a callback stays with AppKit.
///
/// Mount it with [MetalViewMount.metalView] to tie it to a tree. Otherwise
/// add [view] to a container and call [dispose] before disposing of [view].
final class MetalView {
  MetalView({
    void Function(MetalViewSize size)? onResize,
    void Function(PointerInput input)? onPointer,
    void Function(ScrollInput input)? onScroll,
    void Function(MagnifyInput input)? onMagnify,
    bool Function(KeyInput input)? onKey,
    void Function(DropInput input)? onDrop,
  }) {
    if (!Platform.isMacOS || !ffi.onMainThread()) {
      throw StateError('MetalView requires the macOS main thread');
    }
    bool pass<T>(void Function(T)? callback, T Function() input) {
      if (callback == null) return false;
      callback(input());
      return true;
    }

    bool resized(MetalViewSize size) {
      _size = size;
      return pass(onResize, () => size);
    }

    // Kinds follow the enum in metal_view.m.
    bool receive(ffi.MetalEventData data) => switch (data.kind) {
      0 => resized((width: data.x, height: data.y, scale: data.scale)),
      1 => pass(onPointer, () => PointerInput._(data, .down)),
      2 => pass(onPointer, () => PointerInput._(data, .drag)),
      3 => pass(onPointer, () => PointerInput._(data, .up)),
      4 => pass(onScroll, () => ScrollInput._(data)),
      5 => pass(onMagnify, () => MagnifyInput._(data)),
      6 => onKey?.call(KeyInput._(data)) ?? false,
      7 => pass(onDrop, () => DropInput._(data)),
      _ => false,
    };

    final zone = Zone.current;
    _callback = NativeCallable<Bool Function(Pointer<ffi.MetalEventData>)>.isolateLocal((
      Pointer<ffi.MetalEventData> data,
    ) {
      var handled = false;
      zone.runGuarded(() => handled = receive(data.ref));
      return handled;
    }, exceptionalReturn: false);
    _handle = ffi.createMetalView(
      _callback.nativeFunction,
      keys: onKey != null,
      drops: onDrop != null,
    );
    if (_handle == nullptr) {
      _callback.close();
      throw StateError(
        'Could not create a Metal view. Callbacks require a Dart isolate owned by the main thread',
      );
    }
    view = AppKit().wrap(_handle);
  }

  late final NativeCallable<Bool Function(Pointer<ffi.MetalEventData>)> _callback;
  Handle _handle = nullptr;
  MetalViewSize? _size;

  /// The view to add to a container. Dispose of it separately from this object.
  late final AppleView view;

  bool get isDisposed => _handle == nullptr;

  Handle get _live {
    if (isDisposed) throw StateError('Metal view disposed');
    return _handle;
  }

  /// Borrowed CAMetalLayer. Valid until [dispose]. It starts without a device,
  /// with BGRA8 pixels that can only be rendered to.
  Pointer<Void> get layer => ffi.metalLayer(_live);

  /// Null until the view has a size in a window.
  MetalViewSize? get size => _size;

  /// Direct key presses here. Requires `onKey` and a window.
  bool focus() => ffi.focusView(_live);

  /// Stops all callbacks. Finish frames that use [layer] first.
  void dispose() {
    if (isDisposed) return;
    ffi.disposeMetalView(_handle);
    _handle = nullptr;
    _callback.close();
  }
}

extension MetalViewMount on NativeElement {
  /// Mounts a [MetalView] that lives as long as its element. It has no
  /// intrinsic size, so set a width and height or let it grow.
  ({NativeElement element, MetalView metal}) metalView({
    void Function(MetalViewSize size)? onResize,
    void Function(PointerInput input)? onPointer,
    void Function(ScrollInput input)? onScroll,
    void Function(MagnifyInput input)? onMagnify,
    bool Function(KeyInput input)? onKey,
    void Function(DropInput input)? onDrop,
  }) {
    if (platform is! AppKit) throw UnsupportedError('Metal views require AppKit');
    final metal = MetalView(
      onResize: onResize,
      onPointer: onPointer,
      onScroll: onScroll,
      onMagnify: onMagnify,
      onKey: onKey,
      onDrop: onDrop,
    );
    try {
      return (element: mount(metal.view)..onDispose(metal.dispose), metal: metal);
    } catch (_) {
      metal.dispose();
      metal.view.dispose();
      rethrow;
    }
  }
}
