/// Host-independent controls. All coordinates are logical points from top left.
library;

typedef ViewSize = ({double width, double height});
typedef ViewFrame = ({double left, double top, double width, double height});

abstract interface class NativePlatform {
  NativeView container();
  NativeView label(String text, {double fontSize = 14});
  NativeView button(String title, {required void Function() onPressed});
}

/// The creator owns each view, including attached children. Release children
/// before their parent. A layout manager can take over this responsibility.
abstract interface class NativeView {
  ViewSize get intrinsicSize;
  set frame(ViewFrame value);
  void add(NativeView child);
  set text(String value);
  void activate();
  void dispose();
}
