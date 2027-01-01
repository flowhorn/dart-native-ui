part of '../native_ui_components.dart';

/// Adapts the entire native control catalog. The optional [onChanged] is
/// forwarded through a stable listener, even when the widget is replaced.
/// Only construction options (e.g. distinct picker entries) require a new view.
abstract base class ControlWidget<T> extends _NativeWidget {
  const ControlWidget({super.key, this.onChanged, this.restorationId});
  final ValueChanged<T>? onChanged;
  final String? restorationId;

  /// Configure the platform control. Wire user edits to [emit] instead of
  /// capturing this widget's callback in a long-lived native listener.
  ui.Control<T> describe(ValueChanged<T> emit);

  ui.Control<T> _bind(_Element element) => describe((value) {
    if (!element.mounted) return;
    final current = element.widget as ControlWidget<T>;
    current.onChanged?.call(value);
  });

  @override
  ui.NativeElement _create(_Element element) {
    final spec = _bind(element);
    element.lastInput = spec.initial;
    return element.container.control(spec, key: restorationId);
  }

  @override
  bool _compatible(covariant ControlWidget<T> old) => restorationId == old.restorationId;

  @override
  void _patch(_Element element, covariant ControlWidget<T> old) {
    final control = element.native! as ui.ControlElement<T>;
    final spec = _bind(element);
    if (control.spec.runtimeType != spec.runtimeType ||
        !_sameOptions(control.spec.options, spec.options)) {
      control.dispose();
      element.native = element.container.control(spec, key: restorationId);
      element.configureOutput();
      element.tree._dirty = true;
      element.lastInput = spec.initial;
    } else {
      _setControlValue<T>(element, spec.initial);
    }
  }
}

void _setControlValue<T>(_Element element, T next) {
  if (element.lastInput == next) return;
  final control = element.native! as ui.ControlElement<T>;
  // Read back editable controls to avoid echoing user edits and moving the
  // caret. Output-only controls never send edits, so skip that host call.
  if (control.spec.onChanged == null || control.value != next) {
    control.value = next;
  }
  element.lastInput = next;
}

bool _sameOptions(Map<String, Object> a, Map<String, Object> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (final entry in a.entries) {
    final other = b[entry.key];
    final value = entry.value;
    if (value == other) continue;
    if (value is! List<String> || other is! List<String> || value.length != other.length) {
      return false;
    }
    for (var i = 0; i < value.length; i++) {
      if (value[i] != other[i]) return false;
    }
  }
  return true;
}

/// Use a custom factory for any existing core control.
final class NativeControl<T> extends ControlWidget<T> {
  const NativeControl(this.factory, {super.key, super.restorationId, super.onChanged});
  final ui.Control<T> Function(ValueChanged<T> emit) factory;
  @override
  ui.Control<T> describe(ValueChanged<T> emit) => factory(emit);
}

final class Slider extends ControlWidget<double> {
  const Slider({
    super.key,
    super.restorationId,
    this.value,
    this.min = 0,
    this.max = 1,
    super.onChanged,
  });
  final double? value;
  final double min, max;
  @override
  ui.Slider describe(ValueChanged<double> emit) =>
      ui.Slider(value: value, min: min, max: max, onChanged: emit);
}

final class Stepper extends ControlWidget<double> {
  const Stepper({
    super.key,
    super.restorationId,
    this.value,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    super.onChanged,
  });
  final double? value;
  final double min, max, step;
  @override
  ui.Stepper describe(ValueChanged<double> emit) =>
      ui.Stepper(value: value, min: min, max: max, step: step, onChanged: emit);
}

final class ProgressBar extends ControlWidget<double> {
  const ProgressBar({super.key, this.value = 0});
  final double value;
  @override
  ui.ProgressBar describe(ValueChanged<double> emit) => ui.ProgressBar(value: value);
}

final class ActivityIndicator extends ControlWidget<bool> {
  const ActivityIndicator({super.key, this.running = true});
  final bool running;
  @override
  ui.ActivityIndicator describe(ValueChanged<bool> emit) => ui.ActivityIndicator(running: running);
}

final class TextArea extends ControlWidget<String> {
  const TextArea({super.key, super.restorationId, this.value = '', super.onChanged});
  final String value;
  @override
  ui.TextArea describe(ValueChanged<String> emit) => ui.TextArea(value: value, onChanged: emit);
}

final class Toggle extends ControlWidget<bool> {
  const Toggle({super.key, super.restorationId, this.value = false, super.onChanged});
  final bool value;
  @override
  ui.Toggle describe(ValueChanged<bool> emit) => ui.Toggle(value: value, onChanged: emit);
}

final class Checkbox extends ControlWidget<bool> {
  const Checkbox({super.key, super.restorationId, this.value = false, super.onChanged});
  final bool value;
  @override
  ui.Checkbox describe(ValueChanged<bool> emit) => ui.Checkbox(value: value, onChanged: emit);
}

final class Rating extends ControlWidget<int> {
  const Rating({super.key, super.restorationId, this.value = 0, super.onChanged});
  final int value;
  @override
  ui.Rating describe(ValueChanged<int> emit) => ui.Rating(value: value, onChanged: emit);
}

final class ColorWell extends ControlWidget<int> {
  const ColorWell({super.key, super.restorationId, this.value = 0x007aff, super.onChanged});
  final int value;
  @override
  ui.ColorWell describe(ValueChanged<int> emit) => ui.ColorWell(value: value, onChanged: emit);
}

final class TextField extends ControlWidget<String> {
  const TextField({
    super.key,
    super.restorationId,
    this.value = '',
    this.placeholder = '',
    super.onChanged,
  });
  final String value, placeholder;
  @override
  ui.TextField describe(ValueChanged<String> emit) =>
      ui.TextField(value: value, placeholder: placeholder, onChanged: emit);
}

final class SecureField extends ControlWidget<String> {
  const SecureField({
    super.key,
    super.restorationId,
    this.value = '',
    this.placeholder = '',
    super.onChanged,
  });
  final String value, placeholder;
  @override
  ui.SecureField describe(ValueChanged<String> emit) =>
      ui.SecureField(value: value, placeholder: placeholder, onChanged: emit);
}

final class SearchField extends ControlWidget<String> {
  const SearchField({
    super.key,
    super.restorationId,
    this.value = '',
    this.placeholder = '',
    super.onChanged,
  });
  final String value, placeholder;
  @override
  ui.SearchField describe(ValueChanged<String> emit) =>
      ui.SearchField(value: value, placeholder: placeholder, onChanged: emit);
}

final class Picker extends ControlWidget<int> {
  const Picker(this.items, {super.key, super.restorationId, this.selection = 0, super.onChanged});
  final List<String> items;
  final int selection;
  @override
  ui.Picker describe(ValueChanged<int> emit) =>
      ui.Picker(items, selection: selection, onChanged: emit);
}

final class SegmentedControl extends ControlWidget<int> {
  const SegmentedControl(
    this.items, {
    super.key,
    super.restorationId,
    this.selection = 0,
    super.onChanged,
  });
  final List<String> items;
  final int selection;
  @override
  ui.SegmentedControl describe(ValueChanged<int> emit) =>
      ui.SegmentedControl(items, selection: selection, onChanged: emit);
}

final class TabBar extends ControlWidget<int> {
  const TabBar(this.items, {super.key, super.restorationId, this.selection = 0, super.onChanged});
  final List<String> items;
  final int selection;
  @override
  ui.TabBar describe(ValueChanged<int> emit) =>
      ui.TabBar(items, selection: selection, onChanged: emit);
}

final class RadioGroup extends ControlWidget<int> {
  const RadioGroup(
    this.items, {
    super.key,
    super.restorationId,
    this.selection = 0,
    super.onChanged,
  });
  final List<String> items;
  final int selection;
  @override
  ui.RadioGroup describe(ValueChanged<int> emit) =>
      ui.RadioGroup(items, selection: selection, onChanged: emit);
}

final class ListBox extends ControlWidget<int> {
  const ListBox(this.items, {super.key, super.restorationId, this.selection = 0, super.onChanged});
  final List<String> items;
  final int selection;
  @override
  ui.ListBox describe(ValueChanged<int> emit) =>
      ui.ListBox(items, selection: selection, onChanged: emit);
}
