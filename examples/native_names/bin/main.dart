import 'package:native_ui_appkit_sdk/appkit.dart' as ns;
import 'package:native_ui_uikit_sdk/uikit.dart' as ui;
import 'package:native_ui_zero/native_ui_zero.dart';

Future<void> main() => runNativeUi(title: 'Platform views', build: buildExample);

/// An iOS host can call the same builder with its own native_ui root.
void buildExample(NativeElement root) {
  root.style
    ..alignItems = .center
    ..justifyContent = .center
    ..gap = 16;
  final void Function(int) update;
  switch (root.platform) {
    case ns.AppKit appKit:
      final level = ns.NSLevelIndicator()
        ..maxValue = 5
        ..doubleValue = 1;
      root.label('NSLevelIndicator');
      root.mount(appKit.view(level)).style
        ..width = 210
        ..height = 20;
      update = (index) => level.doubleValue = index + 1.0;
    case ui.UIKit uiKit:
      final pages = ui.UIPageControl()
        ..numberOfPages = 5
        ..currentPage = 0;
      root.label('UIPageControl');
      root.mount(uiKit.view(pages)).style
        ..width = 210
        ..height = 36;
      update = (index) => pages.currentPage = index;
    default:
      throw UnsupportedError('Expected an Apple platform');
  }
  root.control(SegmentedControl(['1', '2', '3', '4', '5'], onChanged: update));
}
