"""Package an entrypoint and dart run's code assets for Flutter Zero."""
import json
from pathlib import Path
import platform
import plistlib
import shutil
import subprocess
import sys
import tempfile

from runtime import prepare
from debug import run_debug


def stage_assets(manifest, frameworks, output):
    # Dart's manifest is JSON with leading YAML comments.
    lines = manifest.read_text().splitlines()
    data = json.loads('\n'.join(line for line in lines if not line.startswith('#')))
    for name, location in data['native-assets']['macos_arm64'].items():
        if location[0] != 'absolute':
            raise SystemExit(f'Expected an absolute native library for {name}')
        source = Path(location[1])
        dest = frameworks / source.name
        if dest.exists():
            raise SystemExit(f'Duplicate library {source.name}')
        shutil.copy2(source, dest)
        location[1] = '@executable_path/../Frameworks/' + source.name
    output.write_text(json.dumps(data))


def package(entry, config, manifest, directory, runtime, debug, extra=None):
    contents = directory / 'NativeUI.app/Contents'
    frameworks = contents / 'Frameworks'
    resources = contents / 'Resources'
    binary = contents / 'MacOS/NativeUI'
    binary.parent.mkdir(parents=True)
    (resources / 'flutter_assets').mkdir(parents=True)
    (contents / 'Info.plist').write_bytes(plistlib.dumps({
        'CFBundleExecutable': 'NativeUI', 'CFBundleName': 'Native UI',
        'CFBundleIdentifier': 'org.hippolabs.native-ui.zero',
        'CFBundlePackageType': 'APPL', 'NSHighResolutionCapable': True,
    }))
    engine = 'FlutterMacOS.framework'
    shutil.copytree(runtime / engine, frameworks / engine, symlinks=True)
    shutil.copyfile(runtime / 'sky_engine/LICENSE', resources / 'Engine-LICENSE')
    for name, source in (extra or {}).items():
        dest = resources / name
        dest.parent.mkdir(parents=True, exist_ok=True)
        if Path(source).is_dir():
            shutil.copytree(source, dest, dirs_exist_ok=True)
        else:
            shutil.copy2(source, dest)
    assets = directory / 'assets.json'
    stage_assets(manifest, frameworks, assets)
    sources = []
    if debug:
        for name in ('isolate_snapshot.bin', 'vm_isolate_snapshot.bin'):
            shutil.copyfile(runtime / name, resources / 'flutter_assets' / name)
    else:
        kernel = directory / 'app.dill'
        assembly = directory / 'app.S'
        print(f'Building {entry.name} for Flutter Zero…', flush=True)
        subprocess.run([
            runtime / 'dartaotruntime', runtime / 'gen_kernel_aot.dart.snapshot',
            f'--platform={runtime}/flutter_patched_sdk_product/platform_strong.dill',
            '--target=flutter', '--target-os=macos', '--aot', '-Ddart.vm.product=true',
            f'--packages={config}', f'--native-assets={assets}', '-o', kernel, entry,
        ], check=True)
        subprocess.run([runtime / 'gen_snapshot', '--snapshot_kind=app-aot-assembly',
                        f'--assembly={assembly}', kernel], check=True)
        sources.append(assembly)
    subprocess.run([
        'xcrun', 'clang', '-arch', 'arm64', '-fobjc-arc', '-mmacosx-version-min=14.0',
        '-O2', f'-F{frameworks}', Path(__file__).with_name('host.m'), *sources,
        *([] if debug else ['-Wl,-exported_symbol,_kDart*']), '-Wl,-exported_symbol,_NativeUIFinish',
        '-Wl,-rpath,@executable_path/../Frameworks',
        '-framework', 'AppKit', '-framework', 'FlutterMacOS', '-o', binary,
    ], check=True)
    return binary


if __name__ == '__main__':
    if platform.system() != 'Darwin' or platform.machine() != 'arm64':
        raise SystemExit('Flutter Zero host requires an Apple Silicon Mac.')
    entry, config, manifest = map(Path, sys.argv[1:4])
    debug = '--debug' in sys.argv[4:]
    extra = next((json.loads(a.split('=', 1)[1]) for a in sys.argv[4:] if a.startswith('--resources=')), {})
    cache = config.parent / 'native_ui_zero'
    try:
        runtime = prepare(cache, debug)
        with tempfile.TemporaryDirectory(dir=cache) as tmp:
            binary = package(entry, config, manifest, Path(tmp), runtime, debug, extra)
            if debug:
                sys.exit(run_debug(binary, entry, config, runtime, Path(tmp)))
            sys.exit(subprocess.call([binary]))
    except subprocess.CalledProcessError as error:
        sys.exit(error.returncode)
    except KeyboardInterrupt:
        sys.exit(130)
