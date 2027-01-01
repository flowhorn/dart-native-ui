/// Raw AppKit FFI. Create returns a retained object. Release it exactly once
/// on the main thread, before closing its callback.
library;

import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:native_ui_core/apple.dart';

export 'package:native_ui_core/apple.dart' show ControlConfig, ControlString, ControlStrings;

@Native<Bool Function()>(symbol: 'nui_appkit_main_thread')
external bool onMainThread();

@Native<Handle Function()>(symbol: 'nui_appkit_container')
external Handle createContainer();

@Native<Handle Function(Double)>(symbol: 'nui_appkit_glass')
external Handle createGlass(double cornerRadius);

@Native<Handle Function(Pointer<Utf8>, Double)>(symbol: 'nui_appkit_label')
external Handle createLabel(Pointer<Utf8> text, double fontSize);

Handle createButton(Pointer<Utf8> title, Action action) =>
    _createButton(title, action, NativeApi.initializeApiDLData);

@Native<Handle Function(Pointer<Utf8>, Action, Handle)>(symbol: 'nui_appkit_button')
external Handle _createButton(Pointer<Utf8> title, Action action, Handle api);

@Native<Void Function(Handle, Handle)>(symbol: 'nui_appkit_add')
external void addSubview(Handle parent, Handle child);

@Native<Void Function(Handle, Handle)>(symbol: 'nui_appkit_move_before')
external void moveBefore(Handle child, Handle reference);

@Native<Void Function(Handle, Pointer<Utf8>)>(symbol: 'nui_appkit_text')
external void setText(Handle view, Pointer<Utf8> text);

@Native<Void Function(Handle, Double, Double, Double, Double)>(symbol: 'nui_appkit_frame')
external void setFrame(Handle view, double x, double y, double width, double height);

@Native<Void Function(Handle, Pointer<Double>)>(symbol: 'nui_appkit_measure')
external void measure(Handle view, Pointer<Double> size);

@Native<Void Function(Handle)>(symbol: 'nui_appkit_press')
external void press(Handle view);

@Native<Void Function(Handle)>(symbol: 'nui_appkit_release')
external void release(Handle view);

typedef Resize = Pointer<NativeFunction<Void Function(Double, Double)>>;

Handle openWindow(
  Handle root,
  Pointer<Utf8> title,
  double width,
  double height,
  Resize onResize,
  Action onClose, [
  Handle? sidebar,
]) => _openWindow(
  root,
  title,
  width,
  height,
  onResize,
  onClose,
  NativeApi.initializeApiDLData,
  sidebar ?? nullptr,
);

@Native<Handle Function(Handle, Pointer<Utf8>, Double, Double, Resize, Action, Handle, Handle)>(
  symbol: 'nui_appkit_window',
)
external Handle _openWindow(
  Handle root,
  Pointer<Utf8> title,
  double width,
  double height,
  Resize onResize,
  Action onClose,
  Handle api,
  Handle sidebar,
);

@Native<Void Function(Handle, Double, Double)>(symbol: 'nui_appkit_resize')
external void resizeWindow(Handle window, double width, double height);

@Native<Void Function(Handle)>(symbol: 'nui_appkit_close')
external void closeWindow(Handle window);

Handle createControl(Pointer<ControlConfig> config, Action action) =>
    _createControl(config, action, NativeApi.initializeApiDLData);

@Native<Handle Function(Pointer<ControlConfig>, Action, Handle)>(
  symbol: 'nui_appkit_create_control',
)
external Handle _createControl(Pointer<ControlConfig> config, Action action, Handle api);

@Native<Double Function(Handle)>(symbol: 'nui_appkit_read_double')
external double readDouble(Handle view);

@Native<Void Function(Handle, Double)>(symbol: 'nui_appkit_write_double')
external void writeDouble(Handle view, double value);

@Native<Int64 Function(Handle)>(symbol: 'nui_appkit_read_integer')
external int readInteger(Handle view);

@Native<Void Function(Handle, Int64)>(symbol: 'nui_appkit_write_integer')
external void writeInteger(Handle view, int value);

/// The caller frees the returned data with malloc.free.
@Native<ControlString Function(Handle)>(symbol: 'nui_appkit_read_string')
external ControlString readString(Handle view);

@Native<Void Function(Handle, Pointer<Utf16>, IntPtr)>(symbol: 'nui_appkit_write_string')
external void writeString(Handle view, Pointer<Utf16> data, int length);

@Native<Handle Function(Handle)>(symbol: 'nui_appkit_retain_view')
external Handle retainView(Handle view);

@Native<Void Function(Handle, Int)>(symbol: 'nui_appkit_style')
external void style(Handle view, int role);

@Native<Void Function(Handle, Double, Double)>(symbol: 'nui_appkit_min_size')
external void minimumSize(Handle window, double width, double height);

@Native<Handle Function(Handle)>(symbol: 'nui_appkit_editing_view')
external Handle editingView(Handle window);

@Native<Void Function(Handle, Handle, Handle, Handle)>(symbol: 'nui_appkit_replace_root')
external void replaceRoot(Handle window, Handle previous, Handle next, Handle focus);

/// Event passed to a Metal view callback, borrowed for the call.
final class MetalEventData extends Struct {
  @Int32()
  external int kind;
  @Int32()
  external int button;
  @Int32()
  external int clicks;
  @Int32()
  external int modifiers;
  @Double()
  external double x;
  @Double()
  external double y;
  @Double()
  external double dx;
  @Double()
  external double dy;
  @Double()
  external double scale;
  @Bool()
  external bool precise;
  @Bool()
  external bool began;
  external Pointer<Utf16> text;
  @IntPtr()
  external int length;
}

typedef MetalCallback = Pointer<NativeFunction<Bool Function(Pointer<MetalEventData>)>>;

Handle createMetalView(MetalCallback callback, {required bool keys, required bool drops}) =>
    _createMetalView(callback, keys, drops, NativeApi.initializeApiDLData);

@Native<Handle Function(MetalCallback, Bool, Bool, Handle)>(symbol: 'nui_appkit_metal_view')
external Handle _createMetalView(MetalCallback callback, bool keys, bool drops, Handle api);

/// Borrowed CAMetalLayer, valid as long as [view].
@Native<Handle Function(Handle)>(symbol: 'nui_appkit_metal_layer')
external Handle metalLayer(Handle view);

/// Clears the callback and releases the creator's reference.
@Native<Void Function(Handle)>(symbol: 'nui_appkit_metal_dispose')
external void disposeMetalView(Handle view);

@Native<Bool Function(Handle)>(symbol: 'nui_appkit_focus')
external bool focusView(Handle view);
