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

/// A container that uses system glass on OS 26+ and native blur on older systems.
abstract interface class GlassPlatform implements NativePlatform {
  NativeView glass({double cornerRadius = 18});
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

final class Checkbox extends Control<bool> {
  const Checkbox({bool value = false, void Function(bool)? onChanged})
    : super('checkbox', value, onChanged);
}

/// Opaque sRGB color, encoded as 0xRRGGBB.
final class ColorWell extends Control<int> {
  ColorWell({int value = 0x007aff, void Function(int)? onChanged})
    : super('color', value, onChanged) {
    validate(value);
  }

  @override
  void validate(int value) => RangeError.checkValueInInterval(value, 0, 0xffffff);
}

/// Zero clears the rating. The highest rating is five.
final class Rating extends Control<int> {
  Rating({int value = 0, void Function(int)? onChanged}) : super('rating', value, onChanged) {
    validate(value);
  }

  @override
  void validate(int value) => RangeError.checkValueInInterval(value, 0, 5);
}

final class PageControl extends Control<int> {
  PageControl({required this.pages, int selection = 0, void Function(int)? onChanged})
    : super('pages', selection, onChanged) {
    if (pages < 1) throw ArgumentError.value(pages, 'pages');
    validate(selection);
  }

  final int pages;

  @override
  Map<String, Object> get options => {'pages': pages};

  @override
  void validate(int value) => RangeError.checkValueInInterval(value, 0, pages - 1);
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
  const Field(super.kind, super.initial, super.onChanged, this.placeholder, [this.purpose]);
  final String? purpose;
  final String placeholder;
  @override
  Map<String, Object> get options => {'placeholder': placeholder, 'purpose': ?purpose};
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

/// Plain text with line breaks and native scrolling.
final class TextArea extends Control<String> {
  const TextArea({String value = '', void Function(String)? onChanged})
    : super('area', value, onChanged);
}

final class UsernameField extends Field {
  const UsernameField({
    String value = '',
    String placeholder = '',
    void Function(String)? onChanged,
  }) : super('text', value, onChanged, placeholder, 'username');
}

final class EmailField extends Field {
  const EmailField({String value = '', String placeholder = '', void Function(String)? onChanged})
    : super('text', value, onChanged, placeholder, 'email');
}

final class PhoneField extends Field {
  const PhoneField({String value = '', String placeholder = '', void Function(String)? onChanged})
    : super('text', value, onChanged, placeholder, 'phone');
}

final class UrlField extends Field {
  const UrlField({String value = '', String placeholder = '', void Function(String)? onChanged})
    : super('text', value, onChanged, placeholder, 'url');
}

final class PostalCodeField extends Field {
  const PostalCodeField({
    String value = '',
    String placeholder = '',
    void Function(String)? onChanged,
  }) : super('text', value, onChanged, placeholder, 'postal');
}

final class OneTimeCodeField extends Field {
  const OneTimeCodeField({
    String value = '',
    String placeholder = '',
    void Function(String)? onChanged,
  }) : super('text', value, onChanged, placeholder, 'code');
}

final class IntegerField extends Field {
  const IntegerField({String value = '', String placeholder = '', void Function(String)? onChanged})
    : super('text', value, onChanged, placeholder, 'integer');
}

final class DecimalField extends Field {
  const DecimalField({String value = '', String placeholder = '', void Function(String)? onChanged})
    : super('text', value, onChanged, placeholder, 'decimal');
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

sealed class TemporalControl extends Control<DateTime> {
  TemporalControl(String kind, DateTime? value, void Function(DateTime)? onChanged)
    : super(kind, value ?? DateTime.now(), onChanged);
}

final class DatePicker extends TemporalControl {
  DatePicker({DateTime? value, void Function(DateTime)? onChanged})
    : super('date', value, onChanged);
}

final class TimePicker extends TemporalControl {
  TimePicker({DateTime? value, void Function(DateTime)? onChanged})
    : super('time', value, onChanged);
}

final class DateTimePicker extends TemporalControl {
  DateTimePicker({DateTime? value, void Function(DateTime)? onChanged})
    : super('datetime', value, onChanged);
}

/// A system symbol name, e.g. 'waveform'.
final class SymbolImage extends Control<String> {
  const SymbolImage(String name) : super('symbol', name, null);
}

/// Selects a destination by index. The host owns the page contents.
final class TabBar extends Choice {
  TabBar(List<String> items, {int selection = 0, void Function(int)? onChanged})
    : super('tabs', items, selection, onChanged);
}

/// A native title bar with an optional Back action.
final class NavigationBar extends Control<String> {
  NavigationBar(String title, {void Function()? onBack})
    : super('navigation', title, onBack == null ? null : (_) => onBack());

  @override
  Map<String, Object> get options => {'back': onChanged != null};
}

/// A native source list. Supply one SF Symbol name per row, or omit icons.
final class Sidebar extends Choice {
  Sidebar(
    List<String> items, {
    List<String> icons = const [],
    int selection = 0,
    void Function(int)? onChanged,
  }) : icons = List.unmodifiable(icons),
       super('sidebar', items, selection, onChanged) {
    if (icons.isNotEmpty && icons.length != items.length) {
      throw ArgumentError('Provide an icon for every sidebar item or none');
    }
  }

  final List<String> icons;
  @override
  Map<String, Object> get options => {...super.options, 'icons': icons};
}
