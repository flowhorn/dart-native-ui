part of '../native_ui.dart';

/// Retains covered pages, including their input state. Each page has a native
/// title bar. Back disposes the top page before revealing the previous one.
/// The parent owns [element] and releases the whole stack on disposal.
final class NavigationStack {
  NavigationStack(NativeElement parent, {this.onChanged}) : element = parent.container() {
    element.style.flexGrow = 1;
  }

  final NativeElement element;
  final void Function(String title, int depth)? onChanged;
  final _pages = <({String title, NativeElement page})>[];
  int get depth => _pages.length;
  bool get canPop => depth > 1;
  String? get title => _pages.lastOrNull?.title;

  void push(String title, void Function(NativeElement body) build) {
    final page = element.container();
    try {
      page.style
        ..flexGrow = 1
        ..gap = 12;
      page.control(NavigationBar(title, onBack: depth == 0 ? null : pop));
      final body = page.container();
      body.style.flexGrow = 1;
      build(body);
    } catch (_) {
      page.dispose();
      rethrow;
    }
    _pages.lastOrNull?.page.style.display = .none;
    _pages.add((title: title, page: page));
    _update();
  }

  bool pop() => _popTo(depth - 1);

  bool popToRoot() => _popTo(1);

  bool _popTo(int remaining) {
    element._checkLive();
    if (remaining < 1 || remaining >= depth) return false;
    while (depth > remaining) {
      _pages.removeLast().page.dispose();
    }
    _pages.last.page.style.display = .flex;
    _update();
    return true;
  }

  void _update() {
    element.relayout();
    onChanged?.call(_pages.last.title, depth);
  }
}
