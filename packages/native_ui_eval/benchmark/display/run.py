"""Run one release process and one window-only observer at a time."""
import json
import os
from pathlib import Path
import platform
import shutil
import signal
import subprocess
import sys
import time

from metrics import analyze, markdown

TARGETS = {
    'appkit': 'Direct AppKit',
    'swiftui': 'SwiftUI',
    'zero-retained': 'Zero retained',
    'zero': 'Zero components',
    'flutter': 'Direct Flutter',
    'retained': 'Flutter retained',
    'components': 'Flutter components',
}


def launch(out, app, name):
    driver = out / 'driver.dylib'
    if name == 'appkit-instant':
        command = [out / 'appkit-display']
    elif name in ('appkit', 'swiftui'):
        command = [out / f'{name}-display']
    elif name.startswith('zero'):
        command = ['dart', 'run', 'packages/native_ui_eval/benchmark/appkit/display.dart']
    else:
        driver = app / 'Contents/Frameworks/driver.dylib'
        command = [app / 'Contents/MacOS/native_ui_eval_runner']
    env = dict(os.environ, EVAL_DRIVER=str(driver), EVAL_IMPL=name)
    log = out / f'{name}.log'
    frames = out / f'{name}.frames'
    with log.open('w') as stream, frames.open('w') as capture:
        proc = subprocess.Popen(command, stdout=stream, env=env, start_new_session=True)
        observer = None
        try:
            deadline = time.monotonic() + 120
            while proc.poll() is None and time.monotonic() < deadline:
                ready = next((s for s in log.read_text().splitlines() if s.startswith('ready ')), None)
                if ready:
                    break
                time.sleep(.1)
            else:
                raise RuntimeError(f'{name} failed to show a benchmark window')
            _, pid, number, maximum = ready.split()
            time.sleep(.25)
            observer = subprocess.Popen([out / 'observe', pid, number], stdout=capture)
            deadline = time.monotonic() + 30 + 6 * int(env['EVAL_SECONDS'])
            while proc.poll() is None and time.monotonic() < deadline:
                if observer.poll() is not None:
                    raise RuntimeError(f'Window capture failed for {name}')
                time.sleep(.1)
            if proc.poll() != 0:
                raise RuntimeError(f'{name} stopped or timed out, see {log}')
        finally:
            if observer:
                observer.terminate()
                observer.wait()
            if proc.poll() is None:
                os.killpg(proc.pid, signal.SIGTERM)
                proc.wait(timeout=5)
    results = analyze(log.read_text(), frames.read_text())
    return dict(name=name, maximum_hz=int(maximum), phases=results)


def main(out):
    app = out / 'display_runner/build/macos/Build/Products/Release/native_ui_eval_runner.app'
    names = os.environ.get('EVAL_TARGETS', ','.join(TARGETS)).split(',')
    targets = {**TARGETS, 'appkit-instant': 'AppKit instant meter'}
    if any(n not in targets for n in names):
        raise SystemExit('Choose EVAL_TARGETS from ' + ','.join(targets))
    seconds = int(os.environ['EVAL_SECONDS'])
    if seconds < 2:
        raise SystemExit('EVAL_SECONDS must be at least 2')
    if {'flutter', 'components', 'retained'}.intersection(names):
        shutil.copyfile(out / 'driver.dylib', app / 'Contents/Frameworks/driver.dylib')
        subprocess.run(['codesign', '-f', '-s', '-', '--preserve-metadata=entitlements', app], check=True)
    report = dict(os=platform.mac_ver()[0], seconds=seconds, runs=[])
    for name in names:
        print(f'Running {targets[name]}', flush=True)
        run = launch(out, app, name)
        report['runs'].append(run)
        (out / f'{name}-display.json').write_text(json.dumps(run, indent=2))
        for p in run['phases']:
            if p['workload'] == 'input':
                result = (f"{p['median_ms']:.2f} ms median, {p['p95_ms']:.2f} ms p95, "
                          f"{p['queue_ms']:.2f} ms queue, {p['handler_us']:.1f} µs handler, "
                          f"{p['presentation_ms']:.2f} ms to display, {p['unmatched']} unmatched")
            else:
                result = f"{p['fps']:.1f} fps, {p['missed']}/{p['target']} missed"
            print(f"  {p['hz']} Hz {p['workload']}: {result}, "
                  f"{p['cpu_percent']:.1f}% CPU, {p['footprint_mib']:.1f} MiB", flush=True)
    (out / 'display.json').write_text(json.dumps(report, indent=2))
    (out / 'display.md').write_text(markdown(report, targets))


if __name__ == '__main__':
    main(Path(sys.argv[1]).resolve())
