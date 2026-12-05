#!/usr/bin/env python3
"""Portable source-package validation. Python standard library only."""
import argparse
import ast
import hashlib
from pathlib import Path
import re
import struct
import sys
from urllib.parse import unquote
import zlib

ROOT = Path(__file__).resolve().parent.parent
REQUIRED = ['LICENSE', 'NOTICE', 'NOTICE.md', 'README.md', 'README.zh-CN.md',
            'docs/VALIDATION.md', 'docs/GUIDE.en.md', 'THIRD_PARTY_NOTICES.md',
            'ASSET_PROVENANCE.md', 'scripts/verify.py', '.gitignore',
            'scripts/build.sh', 'scripts/test.sh', 'scripts/check-bundle.py',
            'scripts/package.sh', 'scripts/MakeSkinTemplate.swift', 'assets/runtime-files.txt',
            'Sources/L10n.swift', 'site/index.html', 'site/styles.css', 'site/app.js']
OUTPUTS = {'dist', '.build', '.git', '__pycache__'}
FORBIDDEN = {'.DS_Store', '.agent-memory', '.agents', '.codex', '.visual-qa',
             'evidence', 'ANTIGRAVITY_HANDOFF.md', '.env'}
PRIVATE = re.compile(rb'/(?:' + b'Users|home|var/folders' + rb')/|[A-Za-z]:\\[A-Za-z][A-Za-z0-9 _.-]*\\|'
                     rb'\.agents' + rb'/skills|@(?:gmail|qq|163)\.com|' +
                     b'we' + b'chat|' + '\u5fae\u4fe1\u53f7'.encode('utf-8'), re.I)
SECRET = re.compile(rb'-----BEGIN (?:RSA |EC |OPENSSH )?' + rb'PRIVATE KEY-----|'
                    rb'gh[pousr]_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{40,}')
errors = []

def check(value, message):
    if not value:
        errors.append(message)

def source_files():
    result = []
    for p in sorted(ROOT.rglob('*')):
        parts = p.relative_to(ROOT).parts
        if any(part in OUTPUTS for part in parts):
            continue
        check(not any(part in FORBIDDEN for part in parts), f'Forbidden entry: {p.relative_to(ROOT)}')
        check(not p.is_symlink(), f'Symlink: {p.relative_to(ROOT)}')
        if p.is_file() and not p.is_symlink():
            result.append(p)
    return result

def png_chunks(data):
    if data[:8] != b'\x89PNG\r\n\x1a\n':
        raise ValueError('invalid PNG signature')
    i, result = 8, []
    while i < len(data):
        n = struct.unpack('>I', data[i:i+4])[0]
        kind, body = data[i+4:i+8], data[i+8:i+8+n]
        crc = struct.unpack('>I', data[i+8+n:i+12+n])[0]
        if zlib.crc32(kind+body) & 0xffffffff != crc:
            raise ValueError('PNG CRC mismatch')
        result.append((kind, body)); i += n+12
    if i != len(data) or result[-1][0] != b'IEND':
        raise ValueError('invalid PNG ending')
    return result

def rgba_alpha(chunks):
    width, height, depth, color, comp, filt, interlace = struct.unpack('>IIBBBBB', chunks[0][1])
    if (depth, color, comp, filt, interlace) != (8, 6, 0, 0, 0):
        raise ValueError('template must be non-interlaced 8-bit RGBA')
    raw = zlib.decompress(b''.join(b for k, b in chunks if k == b'IDAT'))
    stride = width*4
    if len(raw) != height*(stride+1):
        raise ValueError('invalid decoded image size')
    previous = bytearray(stride); alpha = set()
    for y in range(height):
        offset = y*(stride+1); mode = raw[offset]; row = bytearray(raw[offset+1:offset+1+stride])
        if mode > 4:
            raise ValueError('invalid PNG row filter')
        for x in range(stride):
            a = row[x-4] if x >= 4 else 0; b = previous[x]; c = previous[x-4] if x >= 4 else 0
            if mode == 1: predictor = a
            elif mode == 2: predictor = b
            elif mode == 3: predictor = (a+b)//2
            elif mode == 4:
                p = a+b-c; pa, pb, pc = abs(p-a), abs(p-b), abs(p-c)
                predictor = a if pa <= pb and pa <= pc else b if pb <= pc else c
            else: predictor = 0
            row[x] = (row[x]+predictor) & 255
        alpha.update(row[3::4]); previous = row
    return alpha

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--write-manifest', action='store_true', help='Record reviewed source hashes, then verify')
    args = parser.parse_args()
    for name in REQUIRED:
        check((ROOT/name).is_file(), f'Missing required file: {name}')
    files = source_files()
    for p in files:
        relative = str(p.relative_to(ROOT)); data = p.read_bytes()
        check(not PRIVATE.search(data), f'Private path/contact marker: {relative}')
        check(not SECRET.search(data), f'Credential marker: {relative}')
        if p.suffix in {'.md', '.swift', '.py', '.sh', '.yml', '.json', '.txt', '.html', '.css', '.js'} or p.name in {'.gitignore', 'LICENSE', 'NOTICE'}:
            check(not data.startswith(b'\xef\xbb\xbf'), f'UTF-8 BOM: {relative}')
            try: text = data.decode('utf-8')
            except UnicodeDecodeError: errors.append(f'Not UTF-8: {relative}'); continue
            if p.suffix == '.py':
                try: ast.parse(text)
                except SyntaxError as exc: errors.append(f'Python syntax: {relative}: {exc.msg}')
            if p.suffix == '.md':
                for target in re.findall(r'\[[^\]]*\]\(([^)]+)\)', text):
                    if re.match(r'[a-z][a-z0-9+.-]*:', target, re.I) or target.startswith('#'):
                        continue
                    path = unquote(target.split('#')[0].split('?')[0]).strip('<>')
                    dest = (p.parent/path).resolve()
                    check(not path.startswith('/') and dest.is_relative_to(ROOT) and dest.exists(),
                          f'Invalid relative link: {relative}: {target}')
        if p.suffix == '.png':
            try:
                chunks = png_chunks(data)
                check(chunks[0][0] == b'IHDR', f'PNG header: {relative}')
                check(not any(k in {b'eXIf', b'iTXt', b'tEXt', b'zTXt', b'caBX'} for k, _ in chunks), f'PNG metadata: {relative}')
                if p.name == '\u900f\u660e\u5355\u56fe\u793a\u4f8b.png':
                    alpha = rgba_alpha(chunks)
                    check(0 in alpha and 255 in alpha, 'Cat sample must have transparent background and visible foreground')
            except (ValueError, IndexError, struct.error, zlib.error) as exc:
                errors.append(f'PNG validation: {relative}: {exc}')
    runtime = ROOT/'assets/runtime-files.txt'
    if runtime.exists():
        names = runtime.read_text(encoding='utf-8').splitlines()
        check(len(names) == 14 and len(set(names)) == 14, 'Expected 14 unique runtime PNG inputs')
        for name in names:
            check(not Path(name).is_absolute() and (ROOT/name).resolve().is_relative_to(ROOT) and (ROOT/name).is_file(), f'Missing/unsafe runtime asset: {name}')
    build = (ROOT/'scripts/build.sh').read_text(encoding='utf-8')
    for name in re.findall(r'\$PROJECT_ROOT/([^"\n]+)', build):
        if '$' not in name and name != 'dist}':
            check((ROOT/name).exists(), f'Missing build input: {name}')
    check('io.github.tao-of-sailing.followpointer' in build, 'Canonical bundle ID changed')
    check('DEPLOYMENT_TARGET=13.0' in build, 'Deployment target changed; review platform claims')
    manifest = ROOT/'SOURCE-MANIFEST.sha256'
    actual = ''.join(f'{hashlib.sha256(p.read_bytes()).hexdigest()}  {p.relative_to(ROOT)}\n'
                     for p in files if p != manifest)
    if args.write_manifest and not errors:
        manifest.write_text(actual, encoding='utf-8')
    check(manifest.is_file() and manifest.read_text(encoding='utf-8') == actual, 'Source manifest mismatch; review changes before --write-manifest')
    if errors:
        for message in errors: print('FAIL:', message, file=sys.stderr)
        return 1
    print(f'VERIFY PASS: {len(files)} source files; required docs, hashes, relative links/build inputs, privacy markers, PNG CRC and true-alpha cat sample')
    print('Portable checks only. Build/logic/resource/desktop and real interaction results belong in docs/VALIDATION.md.')
    return 0

if __name__ == '__main__':
    sys.exit(main())
