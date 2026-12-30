/// Raw AppKit FFI. Create returns a retained object. Release it exactly once
/// on the main thread, before closing its callback.
library;

import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:native_ui_core/apple.dart';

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

Handle createControl(Pointer<Utf8> config, Action action) =>
    _createControl(config, action, NativeApi.initializeApiDLData);

@Native<Handle Function(Pointer<Utf8>, Action, Handle)>(symbol: 'nui_appkit_control')
external Handle _createControl(Pointer<Utf8> config, Action action, Handle api);

/// The caller frees the returned UTF-8 JSON with malloc.free.
@Native<Pointer<Utf8> Function(Handle)>(symbol: 'nui_appkit_read')
external Pointer<Utf8> readValue(Handle view);

@Native<Void Function(Handle, Pointer<Utf8>)>(symbol: 'nui_appkit_write')
external void writeValue(Handle view, Pointer<Utf8> value);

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
