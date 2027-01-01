@TestOn('browser')
library;

import 'package:native_ui/web.dart';
import 'package:native_ui_zero/src/gallery/gallery.dart';
import 'package:test/test.dart';
import 'package:web/web.dart' as dom;

void main() {
  // Firefox ignores focus requests inside the test runner's hidden iframe.
  setUpAll(() {
    dom.window.frameElement?.setAttribute('style', 'visibility: visible');
  });

  test('reset rebuilds hidden SDK content and preserves a usable gallery', () async {
    final mount = dom.HTMLDivElement()
      ..style.width = '1024px'
      ..style.height = '720px';
    dom.document.body!.appendChild(mount);
    addTearDown(() => mount.remove());
    final gallery = Gallery();
    final host = await WebHost.mount(mount, build: gallery.build);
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
    search.value = 'noSuchView';
    search.dispatchEvent(dom.Event('input'));
    expect(mount.textContent, contains('No matching views'));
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

  test('reload preserves the stack, tab, hidden edits and active field', () async {
    final mount = dom.HTMLDivElement()
      ..style.width = '1024px'
      ..style.height = '720px';
    dom.document.body!.appendChild(mount);
    addTearDown(() => mount.remove());
    final gallery = Gallery();
    final host = await WebHost.mount(mount, build: gallery.build);
    addTearDown(host.dispose);
    final sidebar = (host.root.platform as WebPlatform).control(gallery.sidebar);
    addTearDown(sidebar.dispose);
    void page(int index) =>
        (sidebar.element.querySelectorAll('button').item(index)! as dom.HTMLButtonElement).click();
    void click(String title) {
      final buttons = mount.querySelectorAll('button');
      for (var i = 0; i < buttons.length; i++) {
        final node = buttons.item(i)! as dom.HTMLButtonElement;
        if (node.textContent == title && node.offsetWidth > 0) {
          node.click();
          return;
        }
      }
      fail('Missing button $title');
    }

    dom.HTMLInputElement input(String selector) =>
        mount.querySelector(selector)! as dom.HTMLInputElement;
    final slider = input('.nui-slider');
    slider.value = '0.42';
    slider.dispatchEvent(dom.Event('input'));
    page(2);
    click('Open research folder');
    click('Saved');
    const selector = '[placeholder="Note for Saved"]';
    final draft = input(selector);
    draft.focus();
    draft.value = 'Research note';
    draft.dispatchEvent(dom.Event('input'));
    host.reassemble();
    expect(mount.textContent, contains('Hot reloaded  ·  Navigation'));
    expect(input(selector).value, 'Research note');
    expect(dom.document.activeElement, input(selector));
    click('Open field notes');
    host.reassemble();
    click('Back to library');
    page(0);
    expect(input('.nui-slider').value, '0.42');
    expect(mount.querySelector('progress.nui-progress')!.getAttribute('value'), '0.42');
    expect(mount.querySelectorAll('input[list]').length, 1);
    expect(mount.textContent, contains('42%'));

    final restored = input('.nui-slider');
    final meter = mount.querySelector('progress.nui-progress')!;
    restored.value = '0.73';
    restored.dispatchEvent(dom.Event('input'));
    expect(meter.getAttribute('value'), '0.73');
    expect(mount.textContent, contains('Progress  ·  73%'));
    click('Reset all');
    expect(input('.nui-slider'), same(restored));
    expect(restored.value, '0.65');
    expect(meter.getAttribute('value'), '0.65');
    expect(input(selector).value, isEmpty);
    expect(mount.textContent, contains('All controls and fields reset'));
  });
}
