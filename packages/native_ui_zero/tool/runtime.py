"""Fetch the matching Apple Silicon Flutter Zero engine and compiler."""
import hashlib
from pathlib import Path
import subprocess
import tempfile
import zlib

# knopp/flutter_zero 2750f4fc9e845f498151c1cb9b2aaab876158361
ENGINE = 'b62b9c7c4cbc13604b7b1dba48f9cd157e814671'
URL = f'https://engine.flutter0.dev/flutter_infra_release/flutter/{ENGINE}/'
ARCHIVES = {
    'darwin-x64-release/FlutterMacOS.framework.zip':
        'b7094c2520fa6ccf269f185bea668d778287f27cabbece39c186e64cbfbef9a5',
    'darwin-arm64-release/artifacts.zip':
        '8a5235cc90818a264035fc6d89b1ca7738660a1b79410b7c0b8c474a8c7158b8',
    'flutter_patched_sdk_product.zip':
        'f1aaff372192a0f0e60d92582b374dcc26b54b86cab6951a253f79f50d76ac69',
    'sky_engine.zip':
        '7af6f31a1ba399293786d11284dcaf0d2e400463fbe7e8e048dcb3c8c51bbd03',
}
DEBUG_ARCHIVES = {
    'darwin-x64/FlutterMacOS.framework.zip':
        '9109575227478b6c652163b848f1b42ccded51c13a66a6402de6091ec89991ff',
    'darwin-arm64/artifacts.zip':
        '4e997148e91f7a472bf48cfc4f7f1c7850d3eec92655fdb4a644f01f0ac0e5cf',
    'flutter_patched_sdk.zip':
        '7c6f5d3ad37e6fcf92a78a12db8ea1bb7c3b419b1cc7bcaec2dd2551c7776d8e',
    'sky_engine.zip': ARCHIVES['sky_engine.zip'],
}
# Deflated entries in this revision's SDK zip. Avoid downloading the whole SDK.
MEMBERS = {
    'dartaotruntime': ('2970-2109199',
        '3ec55b9e66bd79e299eb13942fec626143f5b84a1974eba4015ecf41f5618bd8'),
    'gen_kernel_aot.dart.snapshot': ('85151471-90498049',
        '523e410665fbac7689bad09175677a1b99f273dfda708e4b6e9a5230fc0cbe6b'),
}


def download(path, checksum, span=None):
    command = ['curl', '-fsSL', '--retry', '2']
    if span:
        command += ['--range', span]
    data = subprocess.check_output(command + [URL + path])
    if hashlib.sha256(data).hexdigest() != checksum:
        raise SystemExit(f'Unexpected SHA-256 for {path} (range {span})')
    return data


def prepare(cache, debug=False):
    target = cache / (ENGINE + '-debug' if debug else ENGINE)
    if target.is_dir():
        return target
    print('Downloading Flutter Zero for macOS arm64…', flush=True)
    cache.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=cache) as tmp:
        folder = Path(tmp)
        stage = folder / 'runtime'
        stage.mkdir()
        for path, digest in (DEBUG_ARCHIVES if debug else ARCHIVES).items():
            archive = folder / 'download.zip'
            archive.write_bytes(download(path, digest))
            if path.endswith('.framework.zip'):
                subprocess.run(['unzip', '-oq', archive, 'FlutterMacOS.framework.zip',
                                '-d', folder], check=True)
                subprocess.run(['unzip', '-oq', folder / 'FlutterMacOS.framework.zip',
                                '-d', stage / 'FlutterMacOS.framework'], check=True)
            else:
                files = ['sky_engine/LICENSE'] if path == 'sky_engine.zip' else []
                subprocess.run(['unzip', '-oq', archive, *files, '-d', stage], check=True)
        for name, (span, digest) in MEMBERS.items():
            if debug and name != 'dartaotruntime':
                continue
            data = download('dart-sdk-darwin-arm64.zip', digest, span)
            (stage / name).write_bytes(zlib.decompress(data, -15))
        (stage / 'dartaotruntime').chmod(0o755)
        stage.rename(target)
    return target
