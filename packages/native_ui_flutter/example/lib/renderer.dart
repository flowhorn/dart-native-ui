import 'package:flutter/widgets.dart';
import 'package:native_ui_flutter/native_ui_flutter.dart' as ui;
import 'package:native_ui_flutter/renderer_support.dart';
import 'package:native_ui_flutter_cupertino/native_ui_flutter_cupertino.dart';
import 'package:native_ui_flutter_material/native_ui_flutter_material.dart';
import 'package:native_ui_gallery/native_ui_gallery.dart';

enum ControlStyle {
  material('Material', GalleryRenderer(MaterialRenderer())),
  cupertino('Cupertino', GalleryRenderer(CupertinoRenderer()));

  const ControlStyle(this.label, this.renderer);
  final GalleryRenderer renderer;
  final String label;
}

const accent = Color(0xff2869ea);
const ink = Color(0xff1d2c44);
const muted = Color(0xff64748b);
const tint = Color(0xffeaf1ff);
const outline = Color(0xffd9e1eb);

class _GalleryPlatform extends ui.FlutterPlatform implements GalleryStyling {
  _GalleryPlatform(super.renderer);
  final roles = Expando<GalleryStyle>();

  @override
  void decorateGalleryView(ui.NativeView view, GalleryStyle role) => roles[view] = role;
}

/// Gallery-only typography and panels, layered over a standalone renderer.
class GalleryRenderer extends ControlRenderer {
  const GalleryRenderer(this.controls);
  final ControlRenderer controls;

  @override
  ui.FlutterPlatform createPlatform() => _GalleryPlatform(this);

  GalleryStyle? _role(ui.FlutterNode n) => (n.platform as _GalleryPlatform).roles[n];

  @override
  TextStyle labelStyle(ui.FlutterLabel node) {
    final role = _role(node);
    return TextStyle(
      fontSize: node.fontSize,
      height: 1.35,
      color: role == GalleryStyle.secondary ? muted : ink,
      fontWeight: role == GalleryStyle.heading ? FontWeight.w600 : FontWeight.normal,
    );
  }

  @override
  Decoration? decoration(ui.FlutterContainer node) {
    final role = _role(node);
    final panel = role == GalleryStyle.panel;
    if (role == null && node.glassRadius == null) return null;
    return BoxDecoration(
      color: panel
          ? const Color(0xffffffff)
          : role == GalleryStyle.separator
          ? outline
          : tint,
      borderRadius: BorderRadius.circular(node.glassRadius ?? 12),
      border: panel ? Border.all(color: outline) : null,
    );
  }

  @override
  Size measureControl(ui.FlutterControl<Object?> control) => controls.measureControl(control);

  @override
  Widget buildControl(BuildContext context, ui.FlutterControl<Object?> node) =>
      controls.buildControl(context, node);
}
