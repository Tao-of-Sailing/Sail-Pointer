#!/usr/bin/env python3
"""Create a reviewable local source snapshot without Git or remote actions."""
import hashlib
import pathlib
import shutil
import tempfile
import zipfile

root = pathlib.Path(__file__).resolve().parent.parent
files = [
    'LICENSE', 'NOTICE', 'NOTICE.md', 'README.md', 'README.zh-CN.md',
    'THIRD_PARTY_NOTICES.md', 'ASSET_PROVENANCE.md', 'docs/VALIDATION.md',
    'scripts/verify.py', '.gitignore',
    '.github/workflows/macos.yml', '.github/workflows/pages.yml',
    'assets/runtime-files.txt',
    'assets/white-cat-concepts/透明单图示例.png',
    'assets/theme-references/ATTRIBUTION.md',
    'assets/theme-references/bibata/LICENSE', 'assets/theme-references/bibata/source.json',
    'assets/theme-references/phinger/LICENSE', 'assets/theme-references/phinger/source.json',
]
for directory in ['Sources', 'Tests']:
    files += [str(p.relative_to(root)) for p in (root / directory).glob('*.swift')]
files += ['scripts/' + name for name in ['build.sh', 'test.sh', 'package.sh', 'check-bundle.py', 'prepare-source.py', 'MakeSkinTemplate.swift']]
files += ['docs/' + name for name in [
    '使用说明.md', 'GUIDE.en.md', 'DIY皮肤使用说明.md', '构建与发布.md',
    '路线图.md', '素材与许可.md', '皮肤格式.md', 'demo-sail-pointer.gif', 'demo-sail-pointer-zh.gif',
    'demo-desktop-en.gif', 'demo-desktop-zh.gif',
    'screenshots/settings-macos.png', 'screenshots/settings-en-light.png',
    'screenshots/settings-en-dark.png', 'screenshots/workshop-en.png',
]]
files += [str(p.relative_to(root)) for p in sorted((root / 'site').rglob('*')) if p.is_file()]
files += (root / 'assets/runtime-files.txt').read_text(encoding='utf-8').splitlines()
files = sorted(set(files))
output = root / 'dist'
output.mkdir(exist_ok=True)
stage = pathlib.Path(tempfile.mkdtemp(prefix='source-review-', dir=output)) / 'Sail-Pointer'
stage.mkdir()
for name in files:
    source = root / name
    assert source.is_file() and not source.is_symlink(), name
    if source.suffix in {'.md', '.swift', '.sh', '.py', '.yml', '.txt', '.html', '.css', '.js'}:
        data = source.read_bytes()
        assert not data.startswith(b'\xef\xbb\xbf'), name
        text = data.decode('utf-8')
        forbidden = ['/' + 'Users' + '/', '/' + 'var' + '/folders/']
        assert not any(item in text for item in forbidden), name
    target = stage / name
    target.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(source, target)
manifest = '\n'.join(f'{hashlib.sha256((stage / n).read_bytes()).hexdigest()}  {n}' for n in files) + '\n'
(stage / 'SOURCE-MANIFEST.sha256').write_text(manifest, encoding='utf-8')
archive = output / 'Sail-Pointer-source-snapshot.zip'
with zipfile.ZipFile(archive, 'w', compression=zipfile.ZIP_DEFLATED) as zipped:
    for path in sorted(stage.rglob('*')):
        if path.is_file():
            zipped.write(path, pathlib.Path('Sail-Pointer') / path.relative_to(stage))
print(stage)
print(archive)
print(f'{len(files)} files; clean snapshot archived')
