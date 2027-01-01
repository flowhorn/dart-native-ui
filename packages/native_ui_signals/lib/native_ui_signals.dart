/// Optional synchronous signals for Native UI components.
library;

import 'package:native_ui_components/native_ui_components.dart';
import 'package:signals_core/signals_core.dart';

export 'package:native_ui_components/native_ui_components.dart';
export 'package:signals_core/signals_core.dart'
    show Signal, ReadonlySignal, Computed, signal, computed, effect, batch, untracked;

/// Tracks only signals read by [builder]. Reconciles its own output on change.
/// The component tree owns the subscription, the caller owns the signals.
final class Watch extends StatefulWidget {
  const Watch(this.builder, {super.key});
  final WidgetBuilder builder;

  @override
  State<Watch> createState() => _WatchState();
}

final class _WatchState extends State<Watch> {
  late Widget child;
  EffectCleanup? _cancel;

  void _subscribe() {
    var initial = true;
    final next = effect(() {
      final result = widget.builder(context);
      if (initial) {
        child = result;
        initial = false;
      } else if (mounted) {
        // Reads in child components do not belong to this watch.
        untracked(() => setState(() => child = result));
      }
    });
    _cancel?.call();
    _cancel = next;
  }

  @override
  void initState() => _subscribe();

  @override
  void didUpdateWidget(Watch oldWidget) => _subscribe();

  @override
  Widget build(BuildContext context) => child;

  @override
  void dispose() => _cancel?.call();
}

/// Only the read belongs to the effect. Host updates must not add dependencies.
Subscribe<T> _subscribe<T>(T Function() read) =>
    (emit) => effect(() {
      final next = read();
      untracked(() => emit(next));
    });

/// Bind a signal to one control. The builder receives its initial value
/// and a stable callback. Use Watch when options or control type can change.
final class SignalControl<T> extends Component {
  const SignalControl(this.value, this.builder, {super.key, this.onChanged});
  final Signal<T> value;
  final ControlWidget<T> Function(T initial, ValueChanged<T> emit) builder;
  final ValueChanged<T>? onChanged;

  void _change(T next) {
    value.value = next;
    onChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) =>
      BoundControl<T>(_subscribe(() => value.value), (initial) => builder(initial, _change));
}

final class SignalText extends Component {
  const SignalText(this.read, {super.key, this.fontSize = 14});
  final String Function() read;
  final double fontSize;
  @override
  Widget build(BuildContext context) => BoundText(_subscribe(read), fontSize: fontSize);
}

final class SignalSlider extends Component {
  const SignalSlider(this.value, {super.key, this.min = 0, this.max = 1});
  final Signal<double> value;
  final double min, max;
  @override
  Widget build(BuildContext context) => BoundControl<double>(
    _subscribe(() => value.value),
    (initial) =>
        Slider(value: initial, min: min, max: max, onChanged: (next) => value.value = next),
  );
}

final class SignalProgressBar extends Component {
  const SignalProgressBar(this.value, {super.key});
  final ReadonlySignal<double> value;
  @override
  Widget build(BuildContext context) =>
      BoundControl<double>(_subscribe(() => value.value), (initial) => ProgressBar(value: initial));
}

final class SignalToggle extends Component {
  const SignalToggle(this.value, {super.key});
  final Signal<bool> value;
  @override
  Widget build(BuildContext context) => BoundControl<bool>(
    _subscribe(() => value.value),
    (initial) => Toggle(value: initial, onChanged: (next) => value.value = next),
  );
}

final class SignalTextField extends Component {
  const SignalTextField(this.value, {super.key, this.placeholder = ''});
  final Signal<String> value;
  final String placeholder;
  @override
  Widget build(BuildContext context) => BoundControl<String>(
    _subscribe(() => value.value),
    (initial) => TextField(
      placeholder: placeholder,
      value: initial,
      onChanged: (next) => value.value = next,
    ),
  );
}
