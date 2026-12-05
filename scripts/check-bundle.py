#!/usr/bin/env python3
"""Check bundle structure and metadata without starting the application."""
import pathlib
import plistlib
import re
import struct
import subprocess
import sys
import zipfile

app = pathlib.Path(sys.argv[1]).resolve()
with (app / 'Contents/Info.plist').open('rb') as f:
    info = plistlib.load(f)
exe = app / 'Contents/MacOS' / info['CFBundleExecutable']
assert exe.is_file() and exe.stat().st_mode & 0o111
assert info['CFBundleIdentifier'] == 'io.github.tao-of-sailing.followpointer'
assert info['LSUIElement'] is True
load = subprocess.check_output(['xcrun', 'vtool', '-show-build', str(exe)], text=True)
assert re.search(r'\bminos\s+13\.0\b', load), load
assert info['LSMinimumSystemVersion'] == '13.0'
subprocess.run(['codesign', '--verify', '--deep', '--strict', str(app)], check=True)
resource = app / 'Contents/Resources'
expected = {'whale-atlas-v1.png', 'captain-helm.png', 'captain-poses.png', 'captain-harbor.png',
            'white-cat-basic.png', 'white-cat-idle-1.png', 'white-cat-idle-2.png', 'app-icon-v2.png',
            'hamster-basic.png', 'hamster-idle-1.png', 'hamster-idle-2.png',
            'signature.png', 'signature-dark.png', 'preview-waves.png', 'AppIcon.icns', 'SkinTemplate.zip'}
assert {p.name for p in resource.iterdir()} == expected
for name in expected:
    data = (resource / name).read_bytes()
    assert data
    if name.endswith('.png'):
        assert data[:8] == b'\x89PNG\r\n\x1a\n'
        width, height = struct.unpack('>II', data[16:24])
        assert width > 0 and height > 0
with zipfile.ZipFile(resource / 'SkinTemplate.zip') as archive:
    assert archive.testzip() is None
    names = set(archive.namelist())
    prefix = '随指而行-皮肤模板/'
    for name in ['basic.png', 'idle-1.png', 'idle-2.png', '使用说明.md', '槽位说明.png',
                 '小白猫示例/basic.png', '小白猫示例/idle-1.png', '小白猫示例/idle-2.png',
                 '单图模板/空白透明画布.png', '单图模板/小白猫-透明单图.png']:
        assert prefix + name in names, name
    assert not archive.read(prefix + '使用说明.md').startswith(b'\xef\xbb\xbf')
arch = subprocess.check_output(['lipo', '-archs', str(exe)], text=True).strip()
assert arch in {'arm64', 'x86_64'}, arch
print(f'BUNDLE PASS: {info["CFBundleShortVersionString"]}, {arch}, minOS 13.0, signature, 14 PNG inputs, template')
