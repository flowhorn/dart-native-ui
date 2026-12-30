@TestOn('browser')
library;

import 'package:native_ui/web.dart';
import 'package:test/test.dart';
import 'package:web/web.dart' as dom;

void main() {
  test('web default uses Yoga frames, retains native input and disposes the host', () async {
    final mount = dom.HTMLDivElement()
      ..style.width = '500px'
      ..style.height = '180px';
    dom.document.body!.appendChild(mount);
    addTearDown(() => mount.remove());
    late ControlElement<String> field;
    late NavigationStack stack;
    final host = await WebHost.mount(
      mount,
      build: (root) {
        expect(root.platform, isA<WebPlatform>());
        root.style.setPadding(.all, 10);
        stack = NavigationStack(root);
        stack.push('First', (page) {
          field = page.control(const TextField(), key: 'draft');
        });
      },
    );
    final input = (field.view as WebView).element as dom.HTMLInputElement;
    expect(input.offsetWidth, 480);
    input.value = 'Draft';
    input.dispatchEvent(dom.Event('input'));
    stack.push('Second', (page) => page.label('Hello'));
    expect(input.offsetWidth, 0);
    expect(stack.pop(), isTrue);
    expect(field.value, 'Draft');
    mount.style.width = '340px';
    host.resize();
    expect(input.offsetWidth, 320);
    host.dispose();
    expect(mount.children.length, 0);
    expect(mount.style.position, '');
    expect(field.isDisposed, isTrue);
  });

  test('reload keeps edits, selection and focus and installs fresh callbacks', () async {
    final mount = dom.HTMLDivElement()
      ..style.width = '500px'
      ..style.height = '240px';
    dom.document.body!.appendChild(mount);
    addTearDown(() => mount.remove());
    final events = <String>[];
    var revision = 0;
    var fail = false;
    void build(NativeElement root) {
      final version = ++revision;
      root.label('revision $version');
      root.control(TextField(onChanged: (v) => events.add('$version $v')), key: 'name');
      root.control(TextField(value: 'default $version'), key: 'unchanged');
      root.control(const TextField());
      if (fail) throw StateError('broken builder');
    }

    final host = await WebHost.mount(mount, build: build, debug: true);
    addTearDown(host.dispose);
    dom.HTMLInputElement input(int index) =>
        mount.querySelectorAll('input').item(index)! as dom.HTMLInputElement;
    final original = host.root;
    final old = input(0);
    old.value = 'Draft';
    old.dispatchEvent(dom.Event('input'));
    input(2).value = 'Temporary';
    input(2).dispatchEvent(dom.Event('input'));
    old.focus();
    old.setSelectionRange(1, 4, 'backward');
    fail = true;
    expect(host.reassemble, throwsStateError);
    expect(host.root, same(original));
    expect(dom.document.activeElement, old);
    expect(original.isDisposed, isFalse);
    fail = false;
    host.reassemble();
    expect(original.isDisposed, isTrue);
    expect(mount.children.length, 1);
    expect(mount.textContent, contains('revision 3'));
    expect(input(0).value, 'Draft');
    expect(input(1).value, 'default 3');
    expect(input(2).value, '');
    expect(dom.document.activeElement, input(0));
    expect(input(0).selectionStart, 1);
    expect(input(0).selectionEnd, 4);
    expect(input(0).selectionDirection, 'backward');
    old.dispatchEvent(dom.Event('input'));
    expect(events, ['1 Draft']);
    input(0).value = 'Edited';
    input(0).dispatchEvent(dom.Event('input'));
    expect(events, ['1 Draft', '3 Edited']);
    host.reassemble();
    expect(input(0).value, 'Edited');
    host.dispose();
    expect(host.reassemble, throwsStateError);
  });
}
