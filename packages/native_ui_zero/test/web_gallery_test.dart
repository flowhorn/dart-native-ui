@TestOn('browser')
library;

import 'package:native_ui/web.dart';
import 'package:test/test.dart';
import 'package:web/web.dart' as dom;

import '../example/gallery.dart';

void main() {
  test('reset rebuilds hidden SDK content and preserves a usable gallery', () async {
    final mount = dom.HTMLDivElement()
      ..style.width = '1024px'
      ..style.height = '720px';
    dom.document.body!.appendChild(mount);
    addTearDown(() => mount.remove());
    final gallery = Gallery();
    final host = await WebHost.mount(mount, build: gallery.build, layout: gallery.layout);
    addTearDown(host.dispose);
    final reset = mount.querySelector('.gallery-glass')! as dom.HTMLButtonElement;
    final search =
        mount.querySelector('.nui-search[placeholder="Find a native class"]')!
            as dom.HTMLInputElement;
    final sidebar = (host.root.platform as WebPlatform).control(gallery.sidebar);
    addTearDown(sidebar.dispose);
    final pages = sidebar.element.querySelectorAll('button');
    void select(int i) => (pages.item(i)! as dom.HTMLButtonElement).click();
    reset.click();
    expect(mount.textContent, contains('All controls and fields reset'));
    select(6);
    search.value = 'NSButton';
    search.dispatchEvent(dom.Event('input'));
    expect(mount.textContent, contains('1 of 55 AppKit views'));
    select(0);
    reset.click();
    expect(search.value, isEmpty);
    select(6);
    expect(mount.textContent, contains('55 of 55 AppKit views'));
    expect(
      (mount.querySelector('.nui-list:last-child')! as dom.HTMLElement).offsetWidth,
      greaterThan(0),
    );
    for (final width in [390, 1024]) {
      mount.style.width = '${width}px';
      host.resize();
      for (var index = 0; index < pages.length; index++) {
        select(index);
        expect(mount.scrollWidth, lessThanOrEqualTo(width), reason: 'Page $index at $width');
      }
    }
  });
}
