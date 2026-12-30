"""Index the generated SDKs without linking either of them into the gallery."""
from pathlib import Path
import re


def generate_index():
    output = Path('packages/native_ui_zero/lib/src/gallery/gallery_index.g.dart')
    lines = ['// Generated from the two SDK packages by tool/gallery_index.py.', '']
    for kit, root in [('appkit', 'NSView'), ('uikit', 'UIView')]:
        source = Path(f'packages/native_ui_{kit}_sdk/lib/sdk.g.dart').read_text()
        parents = dict(re.findall(
            r'^extension type (\w+)\._\(objc.ObjCObject object\$\) implements objc.ObjCObject,(\w+)',
            source, re.MULTILINE))
        views = {root}
        while True:
            added = {name for name, parent in parents.items() if parent in views} - views
            if not added:
                break
            views.update(added)
        if len(views) < 10:
            raise ValueError(f'Check generated declaration format for {kit}')
        lines.append(f'const {kit}Views = {{')
        for name in sorted(views):
            lines.append(f"  '{name}': '{parents[name]}',")
        lines.extend(['};', ''])
        print(f'{kit}: {len(views)} view types')
    output.write_text('\n'.join(lines))


if __name__ == '__main__':
    generate_index()
