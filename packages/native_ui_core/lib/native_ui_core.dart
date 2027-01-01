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

/// A host that retains measurements must drop them when fonts or themes change.
abstract interface class MeasurementCache implements NativeView {
  void invalidateMeasurements();
}

/// Optional view ordering for retained children. Both views already belong
/// to the same parent. A null reference moves the child to the end.
abstract interface class ReorderableView implements NativeView {
  void moveBefore(NativeView child, NativeView? reference);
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

/// A scrollable, single-selection table, independent of the window sidebar.
final class ListBox extends Choice {
  ListBox(List<String> items, {int selection = 0, void Function(int)? onChanged})
    : super('list', items, selection, onChanged);
}

final class RadioGroup extends Choice {
  RadioGroup(List<String> items, {int selection = 0, void Function(int)? onChanged})
    : super('radio', items, selection, onChanged);
}

/// A fixed-title menu. The value is the last action chosen.
final class MenuButton extends Choice {
  MenuButton(this.title, List<String> items, {int selection = 0, void Function(int)? onChanged})
    : super('menu', items, selection, onChanged);
  final String title;
  @override
  Map<String, Object> get options => {...super.options, 'title': title};
}

/// Text input with a drop-down list. Free-form entries are allowed.
final class ComboBox extends Field {
  ComboBox(
    List<String> suggestions, {
    String value = '',
    String placeholder = '',
    void Function(String)? onChanged,
  }) : items = List.unmodifiable(suggestions),
       super('combo', value, onChanged, placeholder) {
    if (items.isEmpty) throw ArgumentError.value(suggestions, 'suggestions');
  }
  final List<String> items;
  @override
  Map<String, Object> get options => {...super.options, 'items': items};
}

/// An inline month calendar.
final class Calendar extends TemporalControl {
  Calendar({DateTime? value, void Function(DateTime)? onChanged})
    : super('calendar', value, onChanged);
}

enum ButtonStyle { plain, bordered, filled, glass }

/// A styled push button whose current value is its title.
final class ActionButton extends Control<String> {
  ActionButton(
    String title, {
    this.symbol,
    this.style = ButtonStyle.bordered,
    required void Function() onPressed,
  }) : super('action', title, (_) => onPressed());
  final String? symbol;
  final ButtonStyle style;
  @override
  Map<String, Object> get options => {'symbol': ?symbol, 'style': style.name};
}

/// A button showing an SF Symbol. Its value is the symbol name.
final class IconButton extends Control<String> {
  IconButton(String symbol, {required this.label, required void Function() onPressed})
    : super('icon', symbol, (_) => onPressed());
  final String label;
  @override
  Map<String, Object> get options => {'label': label};
}

final class ToggleButton extends Control<bool> {
  const ToggleButton(this.title, {bool value = false, void Function(bool)? onChanged})
    : super('toggleButton', value, onChanged);
  final String title;
  @override
  Map<String, Object> get options => {'title': title};
}

final class DisclosureButton extends Control<bool> {
  const DisclosureButton({bool expanded = false, void Function(bool)? onChanged})
    : super('disclosure', expanded, onChanged);
}

/// A capacity meter from zero to one.
final class LevelIndicator extends RangeControl {
  LevelIndicator({double value = 0}) : super('level', value, null, 0, 1);
}

/// A slider with integer stops from zero through [divisions], inclusive.
final class DiscreteSlider extends Control<int> {
  DiscreteSlider({required this.divisions, int value = 0, void Function(int)? onChanged})
    : super('discrete', value, onChanged) {
    RangeError.checkValueInInterval(divisions, 1, 1000, 'divisions');
    validate(value);
  }
  final int divisions;
  @override
  Map<String, Object> get options => {'divisions': divisions};
  @override
  void validate(int value) => RangeError.checkValueInInterval(value, 0, divisions);
}

/// Read-only, selectable text with native copy support.
final class SelectableText extends Control<String> {
  const SelectableText(String text) : super('selectable', text, null);
}

/// Apple text content hints. Availability of suggestions depends on the system.
enum AutofillHint {
  name,
  namePrefix,
  givenName,
  middleName,
  familyName,
  nameSuffix,
  nickname,
  jobTitle,
  organizationName,
  location,
  fullStreetAddress,
  streetAddressLine1,
  streetAddressLine2,
  addressCity,
  addressState,
  addressCityAndState,
  sublocality,
  countryName,
}

final class AutofillField extends Field {
  AutofillField(
    AutofillHint hint, {
    String value = '',
    String placeholder = '',
    void Function(String)? onChanged,
  }) : super('text', value, onChanged, placeholder, hint.name);
}
