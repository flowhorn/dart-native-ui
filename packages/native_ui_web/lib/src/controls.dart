part of '../native_ui_web.dart';

int _nextId = 0;

dom.HTMLElement _controlNode(Control<Object?> spec) => _tag(switch (spec) {
  Field() || Toggle() || Checkbox() || Slider() || DiscreteSlider() || ColorWell() => 'input',
  DatePicker() || DateTimePicker() || TimePicker() => 'input',
  TextArea() => 'textarea',
  ListBox() || Picker() || MenuButton() => 'select',
  ActionButton() || IconButton() || DisclosureButton() || ToggleButton() => 'button',
  LevelIndicator() => 'meter',
  ProgressBar() => 'progress',
  Sidebar() || NavigationBar() => 'nav',
  SelectableText() || SymbolImage() || ActivityIndicator() => 'span',
  Calendar() ||
  Stepper() ||
  SegmentedControl() ||
  RadioGroup() ||
  Rating() ||
  PageControl() ||
  TabBar() => 'div',
});

/// Writes never emit change events. Browser events invoke the Dart callback
/// in the same event turn, after updating the current value.
final class WebControl<T> extends WebView implements ControlView<T> {
  WebControl._(WebPlatform platform, this.spec)
    : _value = spec.initial,
      super._(platform, _controlNode(spec), spec.kind) {
    try {
      _configure(spec);
      value = spec.initial;
    } catch (_) {
      dispose();
      rethrow;
    }
  }

  @override
  ViewSize get intrinsicSize {
    if (_platform.theme == WebTheme.browser && !isDisposed) {
      if (spec is Toggle) return _measureElement();
      if (spec is ActivityIndicator) return (width: 84, height: 18);
    }
    return super.intrinsicSize;
  }

  final Control<T> spec;
  T _value;
  late void Function() _paint;

  @override
  T get value {
    _check();
    return _value;
  }

  @override
  set value(T next) {
    _check();
    spec.validate(next);
    _value = next;
    _paint();
  }

  void _edit(Object next, {bool paint = true}) {
    final typed = next as T;
    spec.validate(typed);
    _value = typed;
    if (paint) _paint();
    spec.onChanged?.call(typed);
  }

  void _dimensions(double width, double height) => _size = (width: width, height: height);
  void _name(String name) => element.setAttribute('aria-label', name);

  void _configure(Control<Object?> description) {
    final node = element;
    switch (description) {
      case Field field:
        _field(field);
      case TextArea():
        final area = node as dom.HTMLTextAreaElement;
        _name('Notes');
        _dimensions(200, 80);
        _paint = () => area.value = value as String;
        _listen(area, 'input', () => _edit(area.value, paint: false));
      case Toggle() || Checkbox():
        final box = node as dom.HTMLInputElement;
        box.type = 'checkbox';
        if (description is Toggle) box.setAttribute('role', 'switch');
        _name(description is Toggle ? 'Toggle' : 'Checkbox');
        _dimensions(description is Toggle ? 42 : 18, description is Toggle ? 24 : 18);
        _paint = () => box.checked = value as bool;
        _listen(box, 'change', () => _edit(box.checked, paint: false));
      case ColorWell():
        final input = node as dom.HTMLInputElement;
        input.type = 'color';
        _name('Color');
        _dimensions(48, 30);
        _paint = () => input.value = '#${(value as int).toRadixString(16).padLeft(6, '0')}';
        _listen(
          input,
          'input',
          () => _edit(int.parse(input.value.substring(1), radix: 16), paint: false),
        );
      case Calendar():
        _calendar();
      case TemporalControl():
        _dateInput(description);
      case Slider() || DiscreteSlider():
        final input = node as dom.HTMLInputElement;
        final discrete = description is DiscreteSlider;
        input.type = 'range';
        input.min = discrete ? '0' : (description as Slider).min.toString();
        input.max = discrete
            ? description.divisions.toString()
            : (description as Slider).max.toString();
        input.step = discrete ? '1' : 'any';
        _name(discrete ? 'Discrete slider' : 'Slider');
        _dimensions(155, 24);
        _paint = () => input.value = value.toString();
        _listen(
          input,
          'input',
          () => _edit(discrete ? input.valueAsNumber.round() : input.valueAsNumber, paint: false),
        );
      case Stepper():
        _stepper(description);
      case LevelIndicator() || ProgressBar():
        final meter = description is LevelIndicator;
        _dimensions(155, 10);
        node.setAttribute('max', '1');
        _name(meter ? 'Capacity' : 'Progress');
        if (meter) {
          node
            ..setAttribute('low', '0.7')
            ..setAttribute('high', '0.9')
            ..setAttribute('optimum', '0');
        }
        _paint = () => node.setAttribute('value', value.toString());
      case ActivityIndicator():
        _dimensions(22, 22);
        final progress = _tag('progress')..setAttribute('aria-hidden', 'true');
        node.appendChild(progress);
        node.setAttribute('role', 'status');
        _paint = () {
          final running = value as bool;
          progress.toggleAttribute('hidden', !running);
          node.setAttribute('aria-busy', '$running');
          _name(running ? 'Loading' : 'Stopped');
        };
      case ListBox() || Picker() || MenuButton():
        _select(description as Choice);
      case RadioGroup():
        _radio(description);
      case Sidebar() || TabBar() || SegmentedControl():
        _choices(
          (description as Choice).items,
          sidebar: description is Sidebar ? description : null,
        );
      case PageControl():
        _choices(List.generate(description.pages, (i) => '${i + 1}'));
      case Rating():
        _rating();
      case NavigationBar():
        if (description.onChanged != null) {
          final back = _tag('button', 'Back');
          node.appendChild(back);
          _listen(back, 'click', () => description.onChanged!(value as String));
        }
        final title = _tag('strong');
        node.appendChild(title);
        _dimensions(240, 36);
        _paint = () => title.textContent = value as String;
      case ActionButton():
        node.classList.add('nui-${description.style.name}');
        if (description.symbol case final symbol?) node.appendChild(_platform._icon(symbol));
        final title = _tag('span');
        node.appendChild(title);
        _paint = () => title.textContent = value as String;
        _listen(node, 'click', () => spec.onChanged!(value));
      case SymbolImage() || IconButton():
        if (description is IconButton) {
          _dimensions(38, 34);
          _name(description.label);
          node.title = description.label;
          _listen(node, 'click', () => spec.onChanged!(value));
        } else {
          _dimensions(26, 26);
          node.setAttribute('role', 'img');
        }
        _paint = () {
          node.textContent = '';
          if (description is SymbolImage) _name(value as String);
          node.appendChild(_platform._icon(value as String));
        };
      case ToggleButton() || DisclosureButton():
        final disclosure = description is DisclosureButton;
        if (description is ToggleButton) {
          node.textContent = description.title;
        } else {
          _name('Show details');
          node.appendChild(_platform._icon('chevron.right'));
          _dimensions(32, 32);
        }
        _paint = () =>
            node.setAttribute(disclosure ? 'aria-expanded' : 'aria-pressed', value.toString());
        _listen(node, 'click', () => _edit(!(value as bool)));
      case SelectableText():
        _paint = () {
          node.textContent = value as String;
          node.title = value as String;
        };
    }
  }

  void _field(Field field) {
    final input = element as dom.HTMLInputElement;
    input.type = switch (field) {
      SecureField() => 'password',
      EmailField() => 'email',
      PhoneField() => 'tel',
      UrlField() => 'url',
      SearchField() => 'search',
      _ => 'text',
    };
    input.placeholder = field.placeholder;
    _name(field.placeholder.isEmpty ? (field.purpose ?? 'Text') : field.placeholder);
    final hint = switch (field.purpose) {
      'username' || 'email' || 'url' || 'name' || 'nickname' => field.purpose,
      'code' => 'one-time-code',
      'phone' => 'tel',
      'postal' => 'postal-code',
      'givenName' => 'given-name',
      'middleName' => 'additional-name',
      'familyName' => 'family-name',
      'namePrefix' => 'honorific-prefix',
      'nameSuffix' => 'honorific-suffix',
      'organizationName' => 'organization',
      'jobTitle' => 'organization-title',
      'fullStreetAddress' => 'street-address',
      'streetAddressLine1' => 'address-line1',
      'streetAddressLine2' => 'address-line2',
      'addressCity' => 'address-level2',
      'addressState' => 'address-level1',
      'sublocality' => 'address-level3',
      'countryName' => 'country-name',
      _ => null,
    };
    if (hint != null) input.autocomplete = hint;
    if (field is IntegerField || field is OneTimeCodeField) input.inputMode = 'numeric';
    if (field is DecimalField) input.inputMode = 'decimal';
    if (field is ComboBox) {
      final suggestions = _tag('datalist')..id = 'nui-items-${_nextId++}';
      for (final item in field.items) {
        suggestions.appendChild(dom.HTMLOptionElement()..value = item);
      }
      input.setAttribute('list', suggestions.id);
      dom.document.body!.appendChild(suggestions);
      _listeners.add(() => suggestions.remove());
    }
    _dimensions(185, 35);
    _paint = () => input.value = value as String;
    _listen(input, 'input', () {
      final text = input.value;
      if ((field is IntegerField && !RegExp(r'^-?[0-9]*$').hasMatch(text)) ||
          (field is DecimalField && !RegExp(r'^-?[0-9]*[.,]?[0-9]*$').hasMatch(text))) {
        _paint();
        return;
      }
      _edit(text, paint: false);
    });
  }

  void _dateInput(TemporalControl field) {
    final input = element as dom.HTMLInputElement;
    final date = field is DatePicker;
    final time = field is TimePicker;
    input.type = date
        ? 'date'
        : time
        ? 'time'
        : 'datetime-local';
    _name(
      date
          ? 'Date'
          : time
          ? 'Time'
          : 'Date and time',
    );
    _dimensions(
      date
          ? 149
          : time
          ? 128
          : 216,
      35,
    );
    _paint = () {
      final stamp = (value as DateTime).toIso8601String();
      input.value = date
          ? stamp.substring(0, 10)
          : time
          ? stamp.substring(11, 16)
          : stamp.substring(0, 16);
    };
    _listen(input, 'change', () {
      final old = value as DateTime;
      final stamp = old.toIso8601String();
      final raw = input.value;
      if (raw.isEmpty) return _paint();
      final text = date
          ? '$raw${stamp.substring(10)}'
          : time
          ? '${stamp.substring(0, 11)}$raw'
          : raw;
      _edit(DateTime.parse(old.isUtc && !text.endsWith('Z') ? '${text}Z' : text));
    });
  }

  void _stepper(Stepper field) {
    final minus = _tag('button', '−')..setAttribute('aria-label', 'Decrement');
    final plus = _tag('button', '+')..setAttribute('aria-label', 'Increment');
    element
      ..appendChild(minus)
      ..appendChild(plus);
    _dimensions(76, 32);
    _paint = () {
      (minus as dom.HTMLButtonElement).disabled = (value as double) <= field.min;
      (plus as dom.HTMLButtonElement).disabled = (value as double) >= field.max;
    };
    void step(double delta) =>
        _edit(((value as double) + delta).clamp(field.min, field.max).toDouble());
    _listen(minus, 'click', () => step(-field.step));
    _listen(plus, 'click', () => step(field.step));
  }

  void _select(Choice spec) {
    final select = element as dom.HTMLSelectElement;
    final menu = spec is MenuButton;
    if (menu) {
      select.appendChild(
        dom.HTMLOptionElement()
          ..text = spec.title
          ..disabled = true,
      );
    }
    for (final item in spec.items) {
      select.appendChild(dom.HTMLOptionElement()..text = item);
    }
    final list = spec is ListBox;
    if (list) select.size = math.min(8, math.max(2, spec.items.length));
    _name(
      menu
          ? spec.title
          : list
          ? 'List'
          : 'Picker',
    );
    _dimensions(list ? 230 : 140, list ? 240 : 35);
    _paint = () => select.selectedIndex = menu ? 0 : value as int;
    _listen(select, 'change', () {
      final index = select.selectedIndex - (menu ? 1 : 0);
      if (index >= 0) _edit(index);
    });
  }

  void _radio(RadioGroup spec) {
    final group = 'nui-group-${_nextId++}';
    final inputs = <dom.HTMLInputElement>[];
    for (final (index, item) in spec.items.indexed) {
      final input = dom.HTMLInputElement()
        ..type = 'radio'
        ..name = group;
      final label = _tag('label')
        ..appendChild(input)
        ..appendChild(_tag('span', item));
      element.appendChild(label);
      inputs.add(input);
      _listen(input, 'change', () {
        if (input.checked) _edit(index);
      });
    }
    _paint = () {
      for (final (i, input) in inputs.indexed) {
        input.checked = value == i;
      }
    };
  }

  void _choices(List<String> labels, {Sidebar? sidebar}) {
    final buttons = <dom.HTMLElement>[];
    final icons = sidebar?.icons ?? const <String>[];
    for (final (index, text) in labels.indexed) {
      final button = _tag('button');
      if (icons.isNotEmpty) button.appendChild(_platform._icon(icons[index]));
      button.appendChild(_tag('span', text));
      element.appendChild(button);
      buttons.add(button);
      _listen(button, 'click', () => _edit(index));
    }
    if (sidebar != null) _dimensions(210, labels.length * 46);
    _paint = () {
      for (final (index, button) in buttons.indexed) {
        button.setAttribute(sidebar == null ? 'aria-pressed' : 'aria-current', '${value == index}');
      }
    };
  }

  void _rating() {
    final stars = <dom.HTMLElement>[];
    for (var n = 1; n <= 5; n++) {
      final star = _tag('button')
        ..setAttribute('aria-label', '$n ${n == 1 ? 'star' : 'stars'}')
        ..appendChild(_platform._icon('star'));
      stars.add(star);
      element.appendChild(star);
      _listen(star, 'click', () => _edit(value == n ? 0 : n));
    }
    _dimensions(128, 28);
    _paint = () {
      for (final (i, star) in stars.indexed) {
        star.setAttribute('aria-pressed', '${i < (value as int)}');
      }
    };
  }
}
