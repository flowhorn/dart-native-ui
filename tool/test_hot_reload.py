"""Drive a real Zero debug session, including compiler and build failures."""
from pathlib import Path
import os
import signal
import subprocess
import tempfile

SOURCE = """
import 'package:native_ui_zero/native_ui_zero.dart';

var builds = 0;
late ControlElement<String> field;

void build(NativeElement root) {
  builds++;
  final previous = builds > 1 ? field : null;
  final next = root.control(const TextField(), key: 'name');
  if (previous != null) {
    print('BUILD REV $builds ${next.value} previousLive=${!previous.isDisposed}');
  }
  if ('REV' == 'broken') throw StateError('intentional build failure');
  field = next;
  root.label('REV');
  root.button('Test', onPressed: () => field.value = 'draft');
}

Future<void> main() => runNativeUi(
  debug: true,
  build: build,
  onReady: (window) async {
    window.root.children.last.view.activate();
    final initial = window.root;
    while (builds < 4) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    if (!initial.isDisposed || window.root.isDisposed || field.value != 'draft') {
      throw StateError('Incorrect ownership or lost state');
    }
    window.root.children.last.view.activate();
    window.close();
  },
);
"""


def test(folder):
    script = folder / 'main.dart'
    script.write_text(SOURCE.replace('REV', 'first'))
    with subprocess.Popen(['dart', 'run', script], stdout=subprocess.PIPE,
                          stderr=subprocess.STDOUT, text=True, start_new_session=True) as process:
        try:
            def expect(message):
                for line in process.stdout:
                    print(line.rstrip(), flush=True)
                    if message in line:
                        return
                raise AssertionError(f'Expected {message}')

            expect('Zero debug ready')
            script.write_text('invalid dart')
            expect('Kept the previous build')
            for index, version in enumerate(['second', 'broken', 'fixed'], start=2):
                script.write_text(SOURCE.replace('REV', version))
                expect(f'BUILD {version} {index} draft previousLive=true')
                expect('Could not rebuild' if version == 'broken' else 'Hot reloaded')
            if process.wait(timeout=10) != 0:
                raise AssertionError('Debug application failed')
        finally:
            if process.poll() is None:
                os.killpg(process.pid, signal.SIGTERM)


if __name__ == '__main__':
    def timeout(*_):
        raise TimeoutError('Timed out waiting for Zero')

    signal.signal(signal.SIGALRM, timeout)
    signal.alarm(90)
    with tempfile.TemporaryDirectory(dir='.dart_tool') as tmp:
        test(Path(tmp))
