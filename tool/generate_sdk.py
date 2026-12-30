"""Generate SDK bindings without duplicating ffigen's root name set per method."""
from finish_sdk import finish
from gallery_index import generate_index
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
from urllib.parse import unquote, urljoin, urlparse


def run(framework):
    config = Path('.dart_tool/package_config.json').resolve()
    data = json.loads(config.read_text())
    with tempfile.TemporaryDirectory(dir=config.parent) as temp:
        directory = Path(temp)
        for package in data['packages']:
            uri = urljoin(config.as_uri(), package['rootUri'])
            if package['name'] == 'ffigen':
                local = directory / 'ffigen'
                shutil.copytree(Path(unquote(urlparse(uri).path)) / 'lib', local / 'lib')
                uri = local.as_uri() + '/'
                # ffigen 23 copies all visible names for every scope. Keep a
                # reference to the parent scope instead. Child names stay local.
                scope = local / 'lib/src/code_generator/scope.dart'
                source = scope.read_text()
                for before, after in [
                    ('_fillNames(const {});', '_fillNames(null);'),
                    ('_fillNames(Set<String> parentUsedNames)', '_fillNames(Namer? parent)'),
                    ('Namer(parentUsedNames.union(_preUsedNames))', 'Namer({..._preUsedNames}, parent)'),
                    ('ns._fillNames(namer._used)', 'ns._fillNames(namer)'),
                    ('Namer(this._used);', 'final Namer? parent; Namer(this._used, [this.parent]);'),
                    ('=> _used.contains(name);', '=> _used.contains(name) || (parent?.isUsed(name) ?? false);'),
                ]:
                    if source.count(before) != 1:
                        raise RuntimeError('Check ffigen version and scope implementation')
                    source = source.replace(before, after)
                scope.write_text(source)
            package['rootUri'] = uri
        patched = directory / 'package_config.json'
        patched.write_text(json.dumps(data))
        subprocess.run(['dart', '--old_gen_heap_size=2000', f'--packages={patched}',
                        'tool/generate.dart', framework], check=True)


if __name__ == '__main__':
    for framework in sys.argv[1:] or ['UIKit', 'AppKit']:
        run(framework)
        finish(framework)
    generate_index()
