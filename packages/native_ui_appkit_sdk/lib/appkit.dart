/// AppKit SDK classes and a bridge to the native_ui view tree.
library;

import 'package:native_ui_appkit/native_ui_appkit.dart';

import 'sdk.g.dart';

export 'package:native_ui_appkit/native_ui_appkit.dart';

export 'sdk.g.dart';

extension AppKitViews on AppKit {
  /// Wrap a detached SDK view for use with NativeElement.mount.
  AppleView view(NSView view) => wrap(view.ref.pointer);
}
