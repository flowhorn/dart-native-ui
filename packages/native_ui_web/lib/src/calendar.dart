part of '../native_ui_web.dart';

extension _MonthView<T> on WebControl<T> {
  void _calendar() {
    _dimensions(278, 285);
    final header = _tag('div');
    final title = _tag('strong')..setAttribute('aria-live', 'polite');
    final prev = _tag('button', '‹')..setAttribute('aria-label', 'Previous month');
    final next = _tag('button', '›')..setAttribute('aria-label', 'Next month');
    header
      ..appendChild(prev)
      ..appendChild(title)
      ..appendChild(next);
    element.appendChild(header);
    final grid = _tag('div');
    element.appendChild(grid);
    for (final day in ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su']) {
      grid.appendChild(_tag('span', day));
    }
    const names = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    var month = value as DateTime;
    final days = <dom.HTMLButtonElement>[];
    void show(DateTime date) {
      month = DateTime.utc(date.year, date.month);
      final name = names[month.month - 1];
      title.textContent = '$name ${month.year}';
      final count = DateTime.utc(month.year, month.month + 1, 0).day;
      final selected = value as DateTime;
      for (final (index, button) in days.indexed) {
        final day = index - month.weekday + 2;
        button.disabled = day < 1 || day > count;
        button.textContent = button.disabled ? '' : '$day';
        button.setAttribute('aria-label', '$name $day, ${month.year}');
        button.setAttribute(
          'aria-pressed',
          '${selected.year == month.year && selected.month == month.month && selected.day == day}',
        );
      }
    }

    for (var index = 0; index < 42; index++) {
      final button = _tag('button') as dom.HTMLButtonElement;
      grid.appendChild(button);
      days.add(button);
      _listen(button, 'click', () {
        final old = value as DateTime;
        final make = old.isUtc ? DateTime.utc : DateTime.new;
        _edit(
          make(
            month.year,
            month.month,
            index - month.weekday + 2,
            old.hour,
            old.minute,
            old.second,
            old.millisecond,
            old.microsecond,
          ),
        );
      });
    }
    _listen(prev, 'click', () => show(DateTime.utc(month.year, month.month - 1)));
    _listen(next, 'click', () => show(DateTime.utc(month.year, month.month + 1)));
    _paint = () => show(value as DateTime);
  }
}
