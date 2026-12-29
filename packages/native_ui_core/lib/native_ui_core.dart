/// Host-independent controls. All coordinates are logical points from top left.
library;

typedef ViewSize = ({double width, double height});
typedef ViewFrame = ({double left, double top, double width, double height});

abstract interface class NativePlatform {
  NativeView container();
  NativeView label(String text, {double fontSize = 14});
  NativeView button(String title, {required void Function() onPressed});
}

/// The creator owns each view, including attached children. Release children
/// before their parent. A layout manager can take over this responsibility.
abstract interface class NativeView {
  ViewSize get intrinsicSize;
  set frame(ViewFrame value);
  void add(NativeView child);
  set text(String value);
  void activate();
  void dispose();
}

/// Optional capability for hosts offering the shared control catalog.
abstract interface class ControlPlatform implements NativePlatform {
  ControlView<T> control<T>(Control<T> spec);
}

abstract interface class ControlView<T> implements NativeView {
  T get value;
  set value(T next);
}

/// A typed description. Only user edits trigger [onChanged].
sealed class Control<T> {
  const Control(this.kind, this.initial, this.onChanged);
  final String kind;
  final T initial;
  final void Function(T)? onChanged;
  Map<String, Object> get options => const {};

  void validate(T value) {}
}

final class Toggle extends Control<bool> {
  const Toggle({bool value = false, void Function(bool)? onChanged})
    : super('toggle', value, onChanged);
}

sealed class RangeControl extends Control<double> {
  RangeControl(super.kind, super.initial, super.onChanged, this.min, this.max) {
    if (!min.isFinite || !max.isFinite || min >= max) {
      throw ArgumentError('Expected finite min < max');
    }
    validate(initial);
  }
  final double min;
  final double max;
  @override
  Map<String, Object> get options => {'min': min, 'max': max};
  @override
  void validate(double value) {
    if (!value.isFinite || value < min || value > max) {
      throw RangeError.range(value, null, null, 'value', 'Expected a value in [$min, $max]');
    }
  }
}

final class Slider extends RangeControl {
  Slider({double min = 0, double max = 1, double? value, void Function(double)? onChanged})
    : super('slider', value ?? min, onChanged, min, max);
}

final class Stepper extends RangeControl {
  Stepper({
    double min = 0,
    double max = 100,
    double? value,
    this.step = 1,
    void Function(double)? onChanged,
  }) : super('stepper', value ?? min, onChanged, min, max) {
    if (!step.isFinite || step <= 0) throw ArgumentError.value(step, 'step');
  }
  final double step;
  @override
  Map<String, Object> get options => {...super.options, 'step': step};
}

final class ProgressBar extends RangeControl {
  ProgressBar({double value = 0}) : super('progress', value, null, 0, 1);
}

final class ActivityIndicator extends Control<bool> {
  const ActivityIndicator({bool running = true}) : super('activity', running, null);
}

sealed class Field extends Control<String> {
  const Field(super.kind, super.initial, super.onChanged, this.placeholder);
  final String placeholder;
  @override
  Map<String, Object> get options => {'placeholder': placeholder};
}

final class TextField extends Field {
  const TextField({String value = '', String placeholder = '', void Function(String)? onChanged})
    : super('text', value, onChanged, placeholder);
}

final class SecureField extends Field {
  const SecureField({String value = '', String placeholder = '', void Function(String)? onChanged})
    : super('secure', value, onChanged, placeholder);
}

final class SearchField extends Field {
  const SearchField({String value = '', String placeholder = '', void Function(String)? onChanged})
    : super('search', value, onChanged, placeholder);
}

sealed class Choice extends Control<int> {
  Choice(super.kind, List<String> options, super.initial, super.onChanged)
    : items = List.unmodifiable(options) {
    validate(initial);
  }
  final List<String> items;
  @override
  Map<String, Object> get options => {'items': items};
  @override
  void validate(int value) => RangeError.checkValidIndex(value, items, 'selection');
}

final class SegmentedControl extends Choice {
  SegmentedControl(List<String> items, {int selection = 0, void Function(int)? onChanged})
    : super('segments', items, selection, onChanged);
}

final class Picker extends Choice {
  Picker(List<String> items, {int selection = 0, void Function(int)? onChanged})
    : super('picker', items, selection, onChanged);
}

final class DatePicker extends Control<DateTime> {
  DatePicker({DateTime? value, void Function(DateTime)? onChanged})
    : super('date', value ?? DateTime.now(), onChanged);
}

/// A system symbol name, e.g. 'waveform'.
final class SymbolImage extends Control<String> {
  const SymbolImage(String name) : super('symbol', name, null);
}

/// Optional synchronous coupling for high-frequency native slider tracking.
abstract interface class ProgressLink implements NativePlatform {
  void linkProgress(
    ControlView<double> slider,
    ControlView<double> progress, {
    NativeView? percent,
  });
}
