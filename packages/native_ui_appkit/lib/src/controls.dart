part of '../native_ui_appkit.dart';

Handle _createControl(Control<Object?> spec, Action action) => using((arena) {
  void string(ffi.ControlString field, String? value) {
    if (value == null) return;
    field.data = value.toNativeUtf16(allocator: arena);
    field.length = value.length;
  }

  void strings(ffi.ControlStrings field, List<String> values) {
    if (values.isEmpty) return;
    final data = arena<ffi.ControlString>(values.length);
    field.data = data;
    field.length = values.length;
    for (var i = 0; i < values.length; i++) {
      string(data[i], values[i]);
    }
  }

  final pointer = arena<ffi.ControlConfig>();
  final config = pointer.ref;
  config.kind = spec.kind.toNativeUtf8(allocator: arena);
  switch (spec) {
    case RangeControl():
      config.minimum = spec.min;
      config.maximum = spec.max;
      if (spec is Stepper) config.step = spec.step;
    case Choice():
      strings(config.items, spec.items);
      if (spec is Sidebar) strings(config.icons, spec.icons);
      if (spec is MenuButton) string(config.title, spec.title);
    case Field():
      string(config.placeholder, spec.placeholder);
      string(config.purpose, spec.purpose);
      if (spec is ComboBox) strings(config.items, spec.items);
    case PageControl():
      config.pages = spec.pages;
    case DiscreteSlider():
      config.divisions = spec.divisions;
    case NavigationBar():
      config.back = spec.onChanged != null;
    case ActionButton():
      string(config.symbol, spec.symbol);
      string(config.style, spec.style.name);
    case IconButton():
      string(config.label, spec.label);
    case ToggleButton():
      string(config.title, spec.title);
    default:
      break;
  }
  return ffi.createControl(pointer, action);
}, calloc);

Object _readValue(Handle view, Control<Object?> spec) {
  if (spec is RangeControl) return ffi.readDouble(view);
  if (spec is Control<bool>) return ffi.readInteger(view) != 0;
  if (spec is TemporalControl) return DateTime.fromMillisecondsSinceEpoch(ffi.readInteger(view));
  if (spec is Control<int>) return ffi.readInteger(view);
  final value = ffi.readString(view);
  if (value.data == nullptr) throw StateError('Cannot read ${spec.kind}');
  try {
    return value.data.toDartString(length: value.length);
  } finally {
    malloc.free(value.data);
  }
}

void _writeValue(Handle view, Object? value) {
  switch (value) {
    case double v:
      ffi.writeDouble(view, v);
    case int v:
      ffi.writeInteger(view, v);
    case bool v:
      ffi.writeInteger(view, v ? 1 : 0);
    case DateTime v:
      ffi.writeInteger(view, v.millisecondsSinceEpoch);
    case String v:
      final data = v.toNativeUtf16();
      try {
        ffi.writeString(view, data, v.length);
      } finally {
        malloc.free(data);
      }
    default:
      throw ArgumentError.value(value, 'value');
  }
}
