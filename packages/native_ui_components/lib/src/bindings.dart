part of '../native_ui_components.dart';

/// Emit the initial value synchronously and return a cancellation callback.
typedef Subscribe<T> = void Function() Function(ValueChanged<T> emit);

/// The text and control bindings own exactly one leaf. A parent update
/// reconciles it normally, including options, keys and restoration IDs.
/// Subsequent emissions update only its value.
sealed class _LeafBinding<T> extends StatefulWidget {
  const _LeafBinding(this.subscribe, {super.key});
  final Subscribe<T> subscribe;
  _NativeWidget _build(T value);
  void _apply(_Element leaf, T value);

  @override
  State createState() => _BindingState<T>();
}

/// A label with a synchronous value source and a fixed font size.
final class BoundText extends _LeafBinding<String> {
  const BoundText(super.subscribe, {super.key, this.fontSize = 14});
  final double fontSize;

  @override
  Text _build(String value) => Text(value, fontSize: fontSize);

  @override
  void _apply(_Element leaf, String value) => Text._setText(leaf, value);
}

/// Bind the value of a control whose construction options stay fixed
/// between parent builds. The factory supplies the initial control and
/// its event handler. It is not called again for value changes.
final class BoundControl<T> extends _LeafBinding<T> {
  const BoundControl(super.subscribe, this.builder, {super.key});
  final ControlWidget<T> Function(T initial) builder;

  @override
  ControlWidget<T> _build(T value) => builder(value);

  @override
  void _apply(_Element leaf, T value) => _setControlValue<T>(leaf, value);
}

final class _BindingState<T> extends State<_LeafBinding<T>> {
  late T _initial;
  void Function()? _cancel;

  void _subscribe() {
    var received = false;
    var starting = true;
    final cancel = widget.subscribe((next) {
      if (!mounted) return;
      if (starting) {
        _initial = next;
        received = true;
      } else {
        widget._apply(_element!.children.single, next);
      }
    });
    if (!received) {
      cancel();
      throw StateError('A binding must emit an initial value synchronously');
    }
    _cancel?.call();
    _cancel = cancel;
    starting = false;
  }

  @override
  void initState() => _subscribe();

  @override
  void didUpdateWidget(_LeafBinding<T> oldWidget) => _subscribe();

  @override
  Widget build(BuildContext context) => widget._build(_initial);

  @override
  void dispose() => _cancel?.call();
}
