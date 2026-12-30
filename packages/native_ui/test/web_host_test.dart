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
}
