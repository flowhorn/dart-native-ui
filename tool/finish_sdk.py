"""Normalize ffigen 23 output for Xcode 27 and Dart."""
from pathlib import Path
import sys


def finish(framework):
    name = framework.lower()
    source = Path(f'.dart_tool/full_{name}_sdk/lib')
    dest = Path(f'packages/native_ui_{name}_sdk/lib')
    for filename in ['sdk.g.dart', 'sdk.g.m']:
        text = (source / filename).read_text()
        if filename.endswith('.m'):
            # Out parameters are autoreleasing under ARC. MTLTexture is only
            # forward-declared by QuartzCore and needs its full protocol.
            text = text.replace('@property id * ', '@property id __autoreleasing * ')
            text = '#import <Metal/Metal.h>\n' + text
        else:
            text = text.replace("extension Deprecated on ", "extension DeprecatedAPI on ")
            text = text.replace('void accessibilitySelectedRows(objc.NSArray selectedRows)',
                                'void setAccessibilitySelectedRows(objc.NSArray selectedRows)')
            text = '// dart format off\n' + text
        text = '\n'.join(line.rstrip() for line in text.splitlines()).rstrip() + '\n'
        (dest / filename).write_text(text)


if __name__ == '__main__':
    finish(sys.argv[1])
