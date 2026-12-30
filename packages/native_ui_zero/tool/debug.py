"""Incrementally compile Dart edits and reassemble a running Zero window."""
import json
import os
from pathlib import Path
import subprocess
import sys
import time
from urllib.parse import unquote, urlencode, urlsplit
from urllib.request import build_opener, ProxyHandler


def send(server, command):
    server.stdin.write(command + '\n')
    server.stdin.flush()


def compile_delta(server, command):
    send(server, command)
    start = server.stdout.readline().strip()
    if not start.startswith('result '):
        raise SystemExit(f'Unexpected compiler response: {start}')
    boundary = start.split()[1]
    changes = {}
    diagnostics = True
    for line in server.stdout:
        line = line.rstrip()
        if line == boundary:
            diagnostics = False
        elif line.startswith(boundary + ' '):
            output, errors = line[len(boundary) + 1:].rsplit(' ', 1)
            return (Path(output) if errors == '0' else None), changes
        elif not diagnostics and line.startswith(('+file:', '-file:')):
            changes[line[1:]] = line[0] == '+'
        else:
            print(line, flush=True)
    raise SystemExit('Flutter Zero compiler exited unexpectedly')


def modified(uri):
    try:
        return Path(unquote(urlsplit(uri).path)).stat().st_mtime_ns
    except FileNotFoundError:
        return None


def service(info):
    address, isolate = info.read_text().splitlines()
    if urlsplit(address).hostname not in ('127.0.0.1', '::1', 'localhost'):
        raise SystemExit('Expected a local Dart VM service')
    client = build_opener(ProxyHandler({}))

    def call(method, **arguments):
        query = urlencode(dict(isolateId=isolate, **arguments))
        with client.open(f'{address}{method}?{query}', timeout=15) as response:
            data = json.load(response)
        if 'error' in data:
            raise RuntimeError(data['error'])
        return data['result']

    return call


def watch(app, server, info, sources):
    while not info.exists():
        if app.poll() is not None:
            return app.returncode
        time.sleep(0.1)
    call = service(info)
    print('Zero debug ready. Save a Dart source file to hot reload.', flush=True)
    pending = set()
    while app.poll() is None:
        time.sleep(0.25)
        if app.poll() is not None:
            break
        current = {uri: modified(uri) for uri in sources}
        edits = {uri for uri in sources if current[uri] != sources[uri]}
        if not edits:
            continue
        pending.update(edits)
        sources.update(current)
        start = time.monotonic()
        command = '\n'.join(['recompile end', *sorted(pending), 'end'])
        output, changes = compile_delta(server, command)
        if output is not None:
            try:
                report = call('reloadSources', rootLibUri=output.as_uri())
                if not report.get('success'):
                    raise RuntimeError(report)
            except RuntimeError as error:
                print('VM rejected reload:', error, file=sys.stderr)
                output = None
        if output is None:
            send(server, 'reject')
            # The compiler acknowledges rollback with an empty result.
            for line in server.stdout:
                if not line.startswith('result '):
                    break
            print('Kept the previous build. Edit and save to retry.', flush=True)
            continue
        send(server, 'accept')
        pending.clear()
        for uri, added in changes.items():
            if added:
                sources.setdefault(uri, modified(uri))
            else:
                sources.pop(uri, None)
        try:
            call('ext.flutter.reassemble')
            print(f'Hot reloaded in {(time.monotonic() - start) * 1000:.0f} ms.', flush=True)
        except RuntimeError as error:
            print('Could not rebuild the UI:', error, file=sys.stderr)
    return app.returncode


def run_debug(binary, entry, config, runtime, folder):
    print(f'Building {entry.name} for Flutter Zero (debug)…', flush=True)
    assets = binary.parents[1] / 'Resources/flutter_assets'
    info = folder / 'service.txt'
    command = [
        runtime / 'dartaotruntime', runtime / 'frontend_server_aot.dart.snapshot',
        f'--sdk-root={runtime}/flutter_patched_sdk/', '--target=flutter',
        '--incremental', '--enable-asserts', '--no-link-platform', '-Dnative_ui.debug=true',
        f'--packages={config}', f'--native-assets={folder}/assets.json',
        f'--output-dill={assets}/kernel_blob.bin',
    ]
    with subprocess.Popen(command, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                          text=True) as server:
        try:
            output, changes = compile_delta(server, f'compile {entry.as_uri()}')
            if not output:
                return 1
            send(server, 'accept')
            sources = {uri: modified(uri) for uri in changes}
            with subprocess.Popen([binary], env=dict(os.environ, NATIVE_UI_SERVICE=str(info))) as app:
                try:
                    return watch(app, server, info, sources)
                except OSError as error:
                    if app.poll() is None:
                        print('Lost the VM service. Relaunch for hot reload:', error, file=sys.stderr)
                    return app.wait()
                finally:
                    if app.poll() is None:
                        app.terminate()
        finally:
            server.terminate()
