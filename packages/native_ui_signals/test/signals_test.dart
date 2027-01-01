@TestOn('browser')
library;

import 'package:native_ui/web.dart' as ui;
import 'package:native_ui_signals/native_ui_signals.dart';
import 'package:test/test.dart';
import 'package:web/web.dart' as dom;

void main() {
  late dom.HTMLDivElement node;
  setUp(() {
    node = dom.HTMLDivElement()
      ..style.width = '400px'
      ..style.height = '300px';
    dom.document.body!.appendChild(node);
    addTearDown(() => node.remove());
  });

  test('a slider edits the signal and meter synchronously without replacing DOM nodes', () async {
    final volume = signal(0.25);
    final name = signal('Ada');
    var reads = 0;
    final page = Column(
      children: [
        SignalSlider(volume),
        SignalProgressBar(volume),
        SignalText(() => '${volume.value * 100}%'),
        SignalTextField(name),
        Watch((_) {
          reads++;
          return Text(name.value);
        }),
      ],
    );
    final host = await ui.WebHost.mount(node, build: page.mount);
    addTearDown(host.dispose);
    final slider = node.querySelector('input[type=range]') as dom.HTMLInputElement;
    final meter = node.querySelector('progress') as dom.HTMLProgressElement;
    slider.value = '0.75';
    slider.dispatchEvent(dom.Event('input'));
    expect(volume.value, 0.75);
    expect(meter.value, 0.75);
    expect(node.textContent, contains('75%'));
    expect(reads, 1);
    expect(node.querySelector('progress'), same(meter));
    volume.value = 0.5;
    expect(slider.valueAsNumber, 0.5);
    expect(node.querySelector('input[type=range]'), same(slider));
    final input = node.querySelector('input[type=text]') as dom.HTMLInputElement;
    input.value = 'Ada Lovelace';
    input.dispatchEvent(dom.Event('input'));
    expect(name.value, 'Ada Lovelace');
    expect(reads, 2);
    host.reassemble();
    expect((node.querySelector('progress') as dom.HTMLProgressElement).value, 0.5);
    name.value = 'Lovelace';
    expect(reads, 4);
    host.dispose();
    name.value = 'Unmounted';
    expect(reads, 4);
  });

  test('bound edits preserve the caret and bypass control construction', () async {
    final name = signal('Ada');
    final edits = <String>[];
    var builds = 0;
    final host = await ui.WebHost.mount(
      node,
      build: SignalControl<String>(name, (initial, emit) {
        builds++;
        return TextField(value: initial, onChanged: emit);
      }, onChanged: edits.add).mount,
    );
    addTearDown(host.dispose);
    final field = node.querySelector('input') as dom.HTMLInputElement;
    field.value = 'Ada Lovelace';
    field.setSelectionRange(2, 5);
    field.dispatchEvent(dom.Event('input'));
    expect(field.selectionStart, 2);
    expect(field.selectionEnd, 5);
    expect(name.value, 'Ada Lovelace');
    batch(() {
      name.value = 'Grace';
      name.value = 'Hopper';
    });
    expect(field.value, 'Hopper');
    expect(edits, ['Ada Lovelace']);
    expect(builds, 1);
    expect(node.querySelector('input'), same(field));
  });

  test('bound text and controls switch sources and reconcile option changes', () async {
    final a = signal(.25), b = signal(.25);
    final second = signal(false), max = signal(1.0);
    var reads = 0;
    final host = await ui.WebHost.mount(
      node,
      build: Watch((_) {
        final level = second.value ? b : a;
        return Column(
          children: [
            SignalSlider(level, max: max.value),
            SignalText(() {
              reads++;
              return 'Value ${level.value}';
            }),
          ],
        );
      }).mount,
    );
    addTearDown(host.dispose);
    dom.HTMLInputElement slider() => node.querySelector('input') as dom.HTMLInputElement;
    final original = slider();
    a.value = .75;
    expect(node.textContent, contains('Value 0.75'));
    second.value = true;
    expect(slider(), same(original));
    expect(slider().valueAsNumber, .25);
    expect(node.textContent, contains('Value 0.25'));
    final count = reads;
    a.value = .5;
    expect(reads, count);
    expect(slider().valueAsNumber, .25);
    max.value = 2;
    expect(slider(), isNot(same(original)));
    b.value = 1.5;
    expect(slider().valueAsNumber, 1.5);
    expect(node.textContent, contains('Value 1.5'));
    final beforeDispose = reads;
    host.dispose();
    b.value = 1.25;
    expect(reads, beforeDispose);
  });

  test('conditional dependencies, removal, and a failed reload release subscriptions', () async {
    final enabled = signal(true), shown = signal(true);
    final a = signal('A'), b = signal('B');
    var reads = 0;
    var fail = false;
    final host = await ui.WebHost.mount(
      node,
      build: (root) {
        Watch(
          (_) => shown.value
              ? Watch((_) {
                  reads++;
                  return Text(enabled.value ? a.value : b.value);
                })
              : const Text('Off'),
        ).mount(root);
        if (fail) throw StateError('intentional');
      },
    );
    addTearDown(host.dispose);
    enabled.value = false;
    a.value = 'ignored';
    expect(reads, 2);
    expect(node.textContent, contains('B'));
    fail = true;
    expect(host.reassemble, throwsStateError);
    b.value = 'changed';
    expect(reads, 4);
    expect(node.textContent, contains('changed'));
    shown.value = false;
    b.value = 'removed';
    expect(node.textContent, contains('Off'));
    expect(reads, 4);
  });

  test('a keyed DOM reorder preserves identity and rebinds the current signal', () async {
    final first = signal('A'), second = signal('B');
    final reversed = signal(false);
    final host = await ui.WebHost.mount(
      node,
      build: Watch(
        (_) => Column(
          children: [
            if (reversed.value) const Text('Header', key: 'title'),
            SignalTextField(reversed.value ? second : first, key: 'input'),
            if (!reversed.value) const Text('Header', key: 'title'),
          ],
        ),
      ).mount,
    );
    addTearDown(host.dispose);
    final input = node.querySelector('input') as dom.HTMLInputElement;
    expect(input.previousElementSibling, isNull);
    reversed.value = true;
    expect(node.querySelector('input'), same(input));
    expect(input.previousElementSibling!.textContent, 'Header');
    expect(input.value, 'B');
    input.value = 'updated';
    input.dispatchEvent(dom.Event('input'));
    expect(second.value, 'updated');
    expect(first.value, 'A');
    first.value = 'unused';
    expect(input.value, 'updated');
  });
}
