part of '../apple.dart';

/// Lengths count UTF-16 code units, including any embedded NULs.
final class ControlString extends Struct {
  external Pointer<Utf16> data;
  @IntPtr()
  external int length;
}

final class ControlStrings extends Struct {
  external Pointer<ControlString> data;
  @IntPtr()
  external int length;
}

/// Mirrors NUIConfig in nui_values.h. Zero unused fields. All buffers are
/// borrowed only for the duration of createControl.
final class ControlConfig extends Struct {
  external Pointer<Utf8> kind;
  @Double()
  external double minimum;
  @Double()
  external double maximum;
  @Double()
  external double step;
  @IntPtr()
  external int pages;
  @IntPtr()
  external int divisions;
  external ControlString title;
  external ControlString label;
  external ControlString symbol;
  external ControlString style;
  external ControlString placeholder;
  external ControlString purpose;
  external ControlStrings items;
  external ControlStrings icons;
  @Bool()
  external bool back;
}

/// Shared Dart conversion for the platform-specific AppKit and UIKit symbols.
final class AppleControlBindings {
  const AppleControlBindings({
    required this.createControl,
    required this.readDouble,
    required this.writeDouble,
    required this.readInteger,
    required this.writeInteger,
    required this.readString,
    required this.writeString,
  });

  final Handle Function(Pointer<ControlConfig>, Action) createControl;
  final double Function(Handle) readDouble;
  final void Function(Handle, double) writeDouble;
  final int Function(Handle) readInteger;
  final void Function(Handle, int) writeInteger;
  final ControlString Function(Handle) readString;
  final void Function(Handle, Pointer<Utf16>, int) writeString;

  Handle create(Control<Object?> spec, Action action) => using((arena) {
    void string(ControlString field, String? value) {
      if (value == null) return;
      field.data = value.toNativeUtf16(allocator: arena);
      field.length = value.length;
    }

    void strings(ControlStrings field, List<String> values) {
      if (values.isEmpty) return;
      final data = arena<ControlString>(values.length);
      field.data = data;
      field.length = values.length;
      for (var i = 0; i < values.length; i++) {
        string(data[i], values[i]);
      }
    }

    final pointer = arena<ControlConfig>();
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
    return createControl(pointer, action);
  }, calloc);

  Object read(Handle view, Control<Object?> spec) {
    if (spec is RangeControl) return readDouble(view);
    if (spec is Control<bool>) return readInteger(view) != 0;
    if (spec is TemporalControl) return DateTime.fromMillisecondsSinceEpoch(readInteger(view));
    if (spec is Control<int>) return readInteger(view);
    final value = readString(view);
    if (value.data == nullptr) throw StateError('Cannot read ${spec.kind}');
    try {
      return value.data.toDartString(length: value.length);
    } finally {
      malloc.free(value.data);
    }
  }

  void write(Handle view, Object? value) {
    switch (value) {
      case double v:
        writeDouble(view, v);
      case int v:
        writeInteger(view, v);
      case bool v:
        writeInteger(view, v ? 1 : 0);
      case DateTime v:
        writeInteger(view, v.millisecondsSinceEpoch);
      case String v:
        final data = v.toNativeUtf16();
        try {
          writeString(view, data, v.length);
        } finally {
          malloc.free(data);
        }
      default:
        throw ArgumentError.value(value, 'value');
    }
  }
}
