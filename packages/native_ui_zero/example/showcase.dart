import 'package:native_ui_appkit/native_ui_appkit.dart';
import 'package:native_ui_zero/native_ui_zero.dart';

Future<void> main() => runNativeUi(
  title: 'Native UI',
  width: 900,
  height: 550,
  onReady: (window) => window.setMinimumSize(860, 528),
  build: (root) => Gallery().build(root),
);

extension on NativeElement {
  void decorate(AppKitStyle role) => (view as AppleView).applyAppKitStyle(role);

  NativeElement row({double gap = 10}) {
    final line = container();
    line.style
      ..flexDirection = .row
      ..alignItems = .center
      ..gap = gap;
    return line;
  }
}

class Gallery {
  final names = <NativeElement, List<String>>{};
  final resetters = <void Function()>[];
  late final NativeElement event;
  late final ControlElement<String> symbol;
  late final ControlElement<bool> spinner;
  late final ControlElement<double> progress;
  late final NativeElement percent;
  late final NativeElement count;
  static const icons = ['paperplane.fill', 'moon.stars.fill', 'heart.fill', 'leaf.fill'];
  static const titles = ['Paper plane', 'Night sky', 'Heart', 'Leaf'];

  void build(NativeElement root) {
    root.style
      ..setPadding(.horizontal, 28)
      ..setPadding(.vertical, 22)
      ..gap = 18;

    final header = root.row(gap: 12);
    final badge = header.container()..decorate(.accentBackground);
    badge.style
      ..width = 44
      ..height = 44
      ..alignItems = .center
      ..justifyContent = .center;
    badge.control(const SymbolImage('slider.horizontal.3'));
    final title = header.label('Control gallery', fontSize: 24)..decorate(.heading);
    title.style.flexGrow = 1;
    header.label('Names', fontSize: 13).decorate(.secondary);
    header.control(
      SegmentedControl(
        ['Dart', 'AppKit', 'UIKit'],
        onChanged: (index) {
          for (final item in names.entries) {
            item.key.text = item.value[index];
          }
          event.text = [
            'Shared Dart names',
            'macOS class names',
            'iOS class names • controls still run on macOS',
          ][index];
        },
      ),
    );

    final columns = root.row(gap: 18);
    columns.style
      ..flexGrow = 1
      ..alignItems = .stretch;
    final inputs = section(columns, 'text.cursor', 'Text and selection');
    final values = section(columns, 'dial.medium', 'Values and feedback');

    cell(inputs, ['TextField', 'NSTextField', 'UITextField'])
            .control(
              TextField(
                placeholder: 'Your name',
                onChanged: (text) {
                  event.text = text.isEmpty ? 'Text cleared' : 'Hello, $text';
                },
              ),
            )
            .style
            .flexGrow =
        1;
    cell(inputs, ['SecureField', 'NSSecureTextField', 'UITextField'])
            .control(
              SecureField(
                placeholder: 'Try masked text',
                onChanged: (text) {
                  event.text = 'Secure field  ·  ${text.runes.length} characters';
                },
              ),
            )
            .style
            .flexGrow =
        1;
    cell(inputs, ['SearchField', 'NSSearchField', 'UISearchBar'])
            .control(
              SearchField(
                placeholder: 'Search symbols',
                onChanged: (text) {
                  final hits = titles.where(
                    (title) => title.toLowerCase().contains(text.toLowerCase()),
                  );
                  event.text = text.isEmpty
                      ? 'Search cleared'
                      : hits.isEmpty
                      ? 'No matching symbols'
                      : hits.join('  ·  ');
                },
              ),
            )
            .style
            .flexGrow =
        1;

    const segments = ['Day', 'Week', 'Year'];
    cell(inputs, ['SegmentedControl', 'NSSegmentedControl', 'UISegmentedControl'])
            .control(
              SegmentedControl(
                segments,
                selection: 1,
                onChanged: (i) {
                  event.text = 'Selected interval  ·  ${segments[i]}';
                },
              ),
            )
            .style
            .flexGrow =
        1;
    cell(inputs, ['Picker', 'NSPopUpButton', 'UIButton + UIMenu'])
            .control(
              Picker(
                titles,
                onChanged: (i) {
                  symbol.value = icons[i];
                  event.text = 'Selected symbol  ·  ${titles[i]}';
                },
              ),
            )
            .style
            .flexGrow =
        1;
    cell(inputs, ['DatePicker', 'NSDatePicker', 'UIDatePicker']).control(
      DatePicker(
        onChanged: (date) => event.text = 'Date  ·  ${date.toIso8601String().split('T').first}',
      ),
    );

    cell(values, ['Toggle', 'NSSwitch', 'UISwitch']).control(
      Toggle(
        value: true,
        onChanged: (on) {
          spinner.value = on;
          event.text = on ? 'Activity started' : 'Activity stopped';
        },
      ),
    );
    final step = cell(values, ['Stepper', 'NSStepper', 'UIStepper']);
    count = step.label('3')..decorate(.number);
    step.control(
      Stepper(
        value: 3,
        min: 0,
        max: 20,
        onChanged: (n) {
          count.text = n.toInt().toString();
          event.text = 'Stepper  ·  ${n.toInt()} of 20';
        },
      ),
    );
    final slider = cell(values, ['Slider', 'NSSlider', 'UISlider']);
    final position = slider.control(
      Slider(
        value: 0.65,
        onChanged: (v) {
          progress.value = v;
          final value = '${(100 * v).round()}%';
          percent.text = value;
          event.text = 'Progress  ·  $value';
        },
      ),
    );
    position.style.flexGrow = 1;
    percent = slider.label('65%')..decorate(.number);
    percent.style.width = 42;
    progress = cell(values, [
      'ProgressBar',
      'NSProgressIndicator',
      'UIProgressView',
    ]).control(ProgressBar(value: 0.65));
    progress.style.flexGrow = 1;
    final activity = cell(values, [
      'ActivityIndicator',
      'NSProgressIndicator',
      'UIActivityIndicatorView',
    ]);
    activity.label('Toggle to start or stop', fontSize: 12).decorate(.secondary);
    spinner = activity.control(const ActivityIndicator());
    final image = cell(values, ['SymbolImage', 'NSImageView', 'UIImageView']);
    image.label('Choose in Picker', fontSize: 12).decorate(.secondary);
    symbol = image.control(const SymbolImage('paperplane.fill'));

    final footer = root.row();
    footer.control(const SymbolImage('bolt.horizontal.circle'));
    event = footer.label('Try a control to see its value here.', fontSize: 13)
      ..decorate(.secondary);
    event.style.flexBasis = 0;
    event.style.flexGrow = 1;
    event.style.flexShrink = 1;
    footer.button(
      'Reset all',
      onPressed: () {
        for (final reset in resetters) {
          reset();
        }
        count.text = '3';
        percent.text = '65%';
        event.text = 'Controls reset';
      },
    );
    for (final section in [inputs, values]) {
      for (final row in section.children) {
        for (final child in row.children.whereType<ControlElement>()) {
          final original = child.value;
          resetters.add(() => child.value = original);
        }
      }
    }
  }

  NativeElement section(NativeElement parent, String icon, String name) {
    final column = parent.container();
    column.style
      ..flexGrow = 1
      ..flexBasis = 0
      ..gap = 10;
    final heading = column.row(gap: 7);
    heading.control(SymbolImage(icon)).style
      ..width = 18
      ..height = 18;
    heading.label(name, fontSize: 15).decorate(.heading);
    final panel = column.container()..decorate(.panel);
    panel.style
      ..flexGrow = 1
      ..setPadding(.horizontal, 16)
      ..setPadding(.vertical, 4);
    return panel;
  }

  NativeElement cell(NativeElement panel, List<String> labels) {
    if (panel.children.isNotEmpty) {
      final line = panel.container()..decorate(.separator);
      line.style.height = 1;
    }
    final row = panel.row(gap: 8);
    row.style
      ..flexBasis = 0
      ..flexGrow = 1
      ..justifyContent = .flexEnd;
    final label = row.label(labels.first, fontSize: 13);
    names[label] = labels;
    label.style
      ..minWidth = 146
      ..flexGrow = 1;
    return row;
  }
}
