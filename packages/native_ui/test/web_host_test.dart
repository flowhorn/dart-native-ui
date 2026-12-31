@TestOn('browser')
library;

import 'package:native_ui/web.dart';
import 'package:test/test.dart';
import 'package:web/web.dart' as dom;

void main() {
  // Firefox ignores focus requests inside the test runner's hidden iframe.
  setUpAll(() {
    dom.window.frameElement?.setAttribute('style', 'visibility: visible');
  });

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

  test('fixed DOM label updates and measures its latest text when constraints change', () async {
    final mount = dom.HTMLDivElement()
      ..style.width = '500px'
      ..style.height = '180px';
    dom.document.body!.appendChild(mount);
    addTearDown(() => mount.remove());
    late NativeElement label;
    final host = await WebHost.mount(
      mount,
      build: (root) {
        label = root.label('A')..style.height = 24;
      },
    );
    addTearDown(host.dispose);
    final element = (label.view as WebView).element;
    label.text = 'An updated label';
    expect(element.textContent, 'An updated label');
    expect(element.offsetWidth, 500);
    host.root.style.alignItems = .flexStart;
    host.root.relayout();
    final longWidth = element.offsetWidth;
    expect(longWidth, inExclusiveRange(0, 500));
    label.text = 'A';
    expect(element.offsetWidth, lessThan(longWidth));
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

  test('theme changes remeasure in place and keep another platform independent', () async {
    final mount = dom.HTMLDivElement()
      ..style.width = '440px'
      ..style.height = '260px';
    dom.document.body!.appendChild(mount);
    addTearDown(() => mount.remove());
    var events = 0;
    final platform = WebPlatform();
    final other = WebPlatform().control(const Toggle());
    dom.document.body!.appendChild(other.element);
    addTearDown(other.dispose);
    late ControlElement<bool> toggle;
    final host = await WebHost.mount(
      mount,
      platform: platform,
      build: (root) {
        root.style.alignItems = .flexStart;
        toggle = root.control(const Toggle(value: true));
        root.control(TextField(onChanged: (_) => events++));
        root.control(Slider(value: 0.3));
      },
    );
    addTearDown(host.dispose);
    final field = mount.querySelector('.nui-text')! as dom.HTMLInputElement;
    final box = mount.querySelector('.nui-toggle')! as dom.HTMLInputElement;
    final styledWidth = toggle.frame.width;
    String appearance(dom.Element e) =>
        dom.window.getComputedStyle(e).getPropertyValue('appearance');
    expect(appearance(box), 'none');
    field.focus();
    field.value = 'Untouched';
    field.dispatchEvent(dom.Event('input'));
    field.setSelectionRange(1, 4);
    platform.theme = WebTheme.browser;
    expect(appearance(box), isNot('none'));
    expect(appearance(other.element), 'none');
    expect(toggle.frame.width, lessThan(styledWidth));
    expect(box.checked, isTrue);
    expect(dom.document.activeElement, field);
    expect(field.selectionStart, 1);
    expect(field.selectionEnd, 4);
    platform.theme = WebTheme.custom;
    expect(field.classList.contains('nui-custom'), isTrue);
    platform.theme = WebTheme.styled;
    expect(toggle.frame.width, styledWidth);
    expect(mount.querySelector('.nui-text'), field);
    expect(field.value, 'Untouched');
    expect(events, 1);
    host.dispose();
    platform.theme = WebTheme.browser;
  });
}
