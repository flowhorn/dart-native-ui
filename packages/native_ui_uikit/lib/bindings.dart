/// Raw UIKit FFI. Create returns a retained object. Release it exactly once
/// on the main thread, before closing its callback.
library;

import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:native_ui_core/apple.dart';

@Native<Bool Function()>(symbol: 'nui_uikit_main_thread')
external bool onMainThread();

@Native<Handle Function()>(symbol: 'nui_uikit_container')
external Handle createContainer();

@Native<Handle Function(Double)>(symbol: 'nui_uikit_glass')
external Handle createGlass(double cornerRadius);

@Native<Handle Function(Pointer<Utf8>, Double)>(symbol: 'nui_uikit_label')
external Handle createLabel(Pointer<Utf8> text, double fontSize);

Handle createButton(Pointer<Utf8> title, Action action) =>
    _createButton(title, action, NativeApi.initializeApiDLData);

@Native<Handle Function(Pointer<Utf8>, Action, Handle)>(symbol: 'nui_uikit_button')
external Handle _createButton(Pointer<Utf8> title, Action action, Handle api);

@Native<Void Function(Handle, Handle)>(symbol: 'nui_uikit_add')
external void addSubview(Handle parent, Handle child);

@Native<Void Function(Handle, Pointer<Utf8>)>(symbol: 'nui_uikit_text')
external void setText(Handle view, Pointer<Utf8> text);

@Native<Void Function(Handle, Double, Double, Double, Double)>(symbol: 'nui_uikit_frame')
external void setFrame(Handle view, double x, double y, double width, double height);

@Native<Void Function(Handle, Pointer<Double>)>(symbol: 'nui_uikit_measure')
external void measure(Handle view, Pointer<Double> size);

@Native<Void Function(Handle)>(symbol: 'nui_uikit_press')
external void press(Handle view);

@Native<Void Function(Handle)>(symbol: 'nui_uikit_release')
external void release(Handle view);

Handle createControl(Pointer<Utf8> config, Action action) =>
    _createControl(config, action, NativeApi.initializeApiDLData);

@Native<Handle Function(Pointer<Utf8>, Action, Handle)>(symbol: 'nui_uikit_control')
external Handle _createControl(Pointer<Utf8> config, Action action, Handle api);

/// The caller frees the returned UTF-8 JSON with malloc.free.
@Native<Pointer<Utf8> Function(Handle)>(symbol: 'nui_uikit_read')
external Pointer<Utf8> readValue(Handle view);

@Native<Void Function(Handle, Pointer<Utf8>)>(symbol: 'nui_uikit_write')
external void writeValue(Handle view, Pointer<Utf8> value);

@Native<Handle Function(Handle)>(symbol: 'nui_uikit_retain_view')
external Handle retainView(Handle view);
