import 'package:native_ui_zero/native_ui_zero.dart';

void check(bool condition, String reason) {
  if (!condition) throw StateError(reason);
}

Future<void> main() {
  var sidebarEvents = 0;
  late NavigationStack stack;
  late ControlElement<String> field;
  late NativeElement first;
  return runNativeUi(
    title: 'Navigation checks',
    width: 720,
    height: 480,
    sidebar: Sidebar(['Home', 'Settings'], onChanged: (_) => sidebarEvents++),
    build: (root) {
      stack = NavigationStack(root);
      stack.push('Home', (body) {
        first = body;
        field = body.control(const TextField());
        body.glass().label('Status');
      });
    },
    onReady: (window) {
      check(sidebarEvents == 0, 'Initial sidebar selection fired an event');
      check(window.root.frame.width < 720, 'Sidebar did not reserve space');
      check(first.frame.width > 0 && !stack.pop(), 'Invalid root page');
      field.value = 'Draft';
      late NativeElement second;
      stack.push('Settings', (body) {
        second = body;
        body.control(const Toggle());
      });
      check(stack.depth == 2 && stack.title == 'Settings', 'Push failed');
      check(first.frame.width == 0 && second.frame.width > 0, 'Page visibility');
      stack.push('Detail', (body) => body.label('Detail'));
      check(stack.pop() && !second.isDisposed, 'Back did not restore settings');
      stack.push('Detail', (body) => body.label('Detail'));
      check(stack.popToRoot() && second.isDisposed, 'Popped pages were retained');
      check(field.value == 'Draft' && first.frame.width > 0, 'Lost the previous page');
      try {
        stack.push('Failed', (body) => throw const FormatException());
      } on FormatException {
        check(stack.element.children.length == 1 && stack.title == 'Home', 'Build rollback failed');
      }
      check(stack.depth == 1 && !stack.canPop, 'Unexpected stack depth');
      print('Sidebar, glass, push, pop, restoration and rollback passed.');
      window.close();
    },
  );
}
