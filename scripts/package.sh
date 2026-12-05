#!/bin/zsh
set -euo pipefail
PROJECT_ROOT="${0:A:h:h}"
BUILD_DIR="${BUILD_DIR:-$PROJECT_ROOT/dist}"
APP_PATH="$BUILD_DIR/.build/随指而行.app"
python3 "$PROJECT_ROOT/scripts/check-bundle.py" "$APP_PATH"
VERSION=$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' "$APP_PATH/Contents/Info.plist")
ARCH=$(lipo -archs "$APP_PATH/Contents/MacOS/PresenterPointer")
OUTPUT="$BUILD_DIR/releases"
mkdir -p "$OUTPUT"
STAGE=$(mktemp -d)
trap 'rm -rf "$STAGE"' EXIT
ditto "$APP_PATH" "$STAGE/随指而行.app"
cat > "$STAGE/安装说明.md" <<'INSTALL'
# Sail-Pointer / 随指而行 本地及预发布安装包说明

1. 解压后先退出旧版本（如正在运行），再将 `随指而行.app` 拖入「应用程序」。
2. **首次打开（Gatekeeper 说明）：** 本安装包使用本地 `ad-hoc` 签名（未经 Developer ID 正式签名或 Apple 公证）。若系统阻止打开，请先点击「取消」，随后前往 **系统设置 → 隐私与安全性** 点击 **仍要打开**（见 Apple 官方说明：https://support.apple.com/zh-cn/102445 ）。切勿关闭系统全局安全设置。
3. **日常操作：** 点击顶部菜单栏帆形图标可打开设置、皮肤工坊、切换皮肤或退出；打开设置或工坊时程序坞显示图标，全部关闭后隐藏程序坞且效果继续运行。前台按 `⌘W` 关闭窗口，`⌘Q` 退出进程，`⌘⇧⌥H` 暂停或恢复效果。
4. **English Quick Note:** Unnotarized ad-hoc signed build. Drag `随指而行.app` into `/Applications`. If blocked by Gatekeeper, click Cancel, then open **System Settings → Privacy & Security → Open Anyway** (https://support.apple.com/en-us/102445).
5. **许可说明：** 源码、脚本与内置角色/海浪素材适用 Apache-2.0（见 `LICENSE` 与 `NOTICE`）；`Tao.S` 品牌标识与署名保留版权（见 `ASSET_PROVENANCE.md` 与 `THIRD_PARTY_NOTICES.md`）。
INSTALL
cp "$PROJECT_ROOT/NOTICE.md" "$STAGE/NOTICE.md"
cp "$PROJECT_ROOT/THIRD_PARTY_NOTICES.md" "$STAGE/THIRD_PARTY_NOTICES.md"
cp "$PROJECT_ROOT/ASSET_PROVENANCE.md" "$STAGE/ASSET_PROVENANCE.md"
if [[ -f "$PROJECT_ROOT/NOTICE" ]]; then cp "$PROJECT_ROOT/NOTICE" "$STAGE/NOTICE"; fi
mkdir -p "$STAGE/docs" "$STAGE/assets/theme-references/bibata" "$STAGE/assets/theme-references/phinger"
cp "$PROJECT_ROOT/docs/素材与许可.md" "$STAGE/docs/素材与许可.md"
cp "$PROJECT_ROOT/assets/runtime-files.txt" "$STAGE/assets/runtime-files.txt"
cp "$PROJECT_ROOT/assets/theme-references/ATTRIBUTION.md" "$STAGE/assets/theme-references/ATTRIBUTION.md"
for theme in bibata phinger; do
    cp "$PROJECT_ROOT/assets/theme-references/$theme/LICENSE" "$PROJECT_ROOT/assets/theme-references/$theme/source.json" "$STAGE/assets/theme-references/$theme/"
done
if [[ -f "$PROJECT_ROOT/LICENSE" ]]; then cp "$PROJECT_ROOT/LICENSE" "$STAGE/LICENSE"; fi
NAME="Sail-Pointer-$VERSION-macos-$ARCH-adhoc.zip"
python3 - "$STAGE" "$OUTPUT/$NAME" <<'ZIP'
import os, pathlib, stat, sys, time, zipfile
stage = pathlib.Path(sys.argv[1])
out_zip = pathlib.Path(sys.argv[2])
with zipfile.ZipFile(out_zip, 'w', compression=zipfile.ZIP_DEFLATED, compresslevel=6) as zf:
    for item in sorted(stage.rglob('*')):
        rel = item.relative_to(stage)
        if any(part == '.DS_Store' or part.startswith('._') for part in rel.parts):
            continue
        st = item.lstat()
        mtime = time.localtime(st.st_mtime)[:6]
        arcname = rel.as_posix() + ('/' if item.is_dir() else '')
        zi = zipfile.ZipInfo(arcname, date_time=mtime)
        zi.create_system = 3
        zi.flag_bits |= 0x800
        if item.is_symlink():
            zi.external_attr = (stat.S_IFLNK | 0o777) << 16
            zf.writestr(zi, os.readlink(item).encode('utf-8'))
        elif item.is_dir():
            zi.external_attr = ((stat.S_IFDIR | stat.S_IMODE(st.st_mode)) << 16) | 0x10
            zf.writestr(zi, b'')
        else:
            zi.external_attr = (stat.S_IFREG | stat.S_IMODE(st.st_mode)) << 16
            zi.compress_type = zipfile.ZIP_DEFLATED
            zf.writestr(zi, item.read_bytes())
ZIP
(cd "$OUTPUT" && shasum -a 256 "$NAME" > "$NAME.sha256")
print -r -- "$OUTPUT/$NAME"
