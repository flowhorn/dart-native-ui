/// UIKit SDK classes and a bridge to the native_ui view tree.
library;

import 'package:native_ui_uikit/native_ui_uikit.dart';

import 'sdk.g.dart';

export 'package:native_ui_uikit/native_ui_uikit.dart';

export 'sdk.g.dart';

extension UIKitViews on UIKit {
  /// Wrap a detached SDK view for use with NativeElement.mount.
  AppleView view(UIView view) => wrap(view.ref.pointer);
}
