#!/bin/zsh
set -euo pipefail
PROJECT_ROOT="${0:A:h:h}"
BUILD_DIR="${BUILD_DIR:-$PROJECT_ROOT/dist}"
ARCH="${ARCH:-$(uname -m)}"
case "$ARCH" in arm64|x86_64) ;; *) print -u2 -- "Unsupported ARCH: $ARCH"; exit 2 ;; esac
APP_PATH="$BUILD_DIR/.build/随指而行.app"
DEPLOYMENT_TARGET=13.0
mkdir -p "$APP_PATH/Contents/MacOS" "$APP_PATH/Contents/Resources"
xcrun swiftc -target "$ARCH-apple-macosx$DEPLOYMENT_TARGET" -module-cache-path "$BUILD_DIR/.module-cache" -O -framework AppKit -framework Carbon "$PROJECT_ROOT/Sources/ModifierBindings.swift" "$PROJECT_ROOT/Sources/SkinLibrary.swift" "$PROJECT_ROOT/Sources/WhaleLife.swift" "$PROJECT_ROOT/Sources/CaptainSkin.swift" "$PROJECT_ROOT/Sources/WhiteCatSkin.swift" "$PROJECT_ROOT/Sources/HamsterSkin.swift" "$PROJECT_ROOT/Sources/CustomSkinRenderer.swift" "$PROJECT_ROOT/Sources/L10n.swift" "$PROJECT_ROOT/Sources/SkinWorkshop.swift" "$PROJECT_ROOT/Sources/SettingsPanel.swift" "$PROJECT_ROOT/Sources/main.swift" -o "$APP_PATH/Contents/MacOS/PresenterPointer"
cp "$PROJECT_ROOT/assets/deepseek-whale/whale-atlas-v1.png" "$APP_PATH/Contents/Resources/whale-atlas-v1.png"
sips -Z 384 "$PROJECT_ROOT/assets/captain-design/海风木艇.png" --out "$APP_PATH/Contents/Resources/captain-helm.png" >/dev/null
sips -Z 768 "$PROJECT_ROOT/assets/captain-design/船长动作.png" --out "$APP_PATH/Contents/Resources/captain-poses.png" >/dev/null
sips -Z 768 "$PROJECT_ROOT/assets/captain-design/港湾待机.png" --out "$APP_PATH/Contents/Resources/captain-harbor.png" >/dev/null
cp "$PROJECT_ROOT/assets/white-cat-concepts/基础交互.png" "$APP_PATH/Contents/Resources/white-cat-basic.png"
cp "$PROJECT_ROOT/assets/white-cat-concepts/待机一.png" "$APP_PATH/Contents/Resources/white-cat-idle-1.png"
cp "$PROJECT_ROOT/assets/white-cat-concepts/待机二.png" "$APP_PATH/Contents/Resources/white-cat-idle-2.png"
cp "$PROJECT_ROOT/assets/hamster-design/基础交互.png" "$APP_PATH/Contents/Resources/hamster-basic.png"
cp "$PROJECT_ROOT/assets/hamster-design/待机一.png" "$APP_PATH/Contents/Resources/hamster-idle-1.png"
cp "$PROJECT_ROOT/assets/hamster-design/待机二.png" "$APP_PATH/Contents/Resources/hamster-idle-2.png"
cp "$PROJECT_ROOT/assets/app-icon/app-icon-v2.png" "$APP_PATH/Contents/Resources/app-icon-v2.png"
cp "$PROJECT_ROOT/assets/follow-pointer-design/signature.png" "$APP_PATH/Contents/Resources/signature.png"
cp "$PROJECT_ROOT/assets/follow-pointer-design/signature-dark.png" "$APP_PATH/Contents/Resources/signature-dark.png"
cp "$PROJECT_ROOT/assets/follow-pointer-design/preview-waves.png" "$APP_PATH/Contents/Resources/preview-waves.png"
TEMPLATE_PATH="$BUILD_DIR/.template/随指而行-皮肤模板"
xcrun swift -module-cache-path "$BUILD_DIR/.module-cache" "$PROJECT_ROOT/scripts/MakeSkinTemplate.swift" "$PROJECT_ROOT" "$TEMPLATE_PATH"
python3 - "$TEMPLATE_PATH" "$APP_PATH/Contents/Resources/SkinTemplate.zip" <<'ZIP'
import pathlib, sys, zipfile
folder = pathlib.Path(sys.argv[1])
with zipfile.ZipFile(sys.argv[2], 'w', compression=zipfile.ZIP_DEFLATED) as archive:
    for file in sorted(folder.rglob('*')):
        if file.is_file() and not any(part.startswith('.') for part in file.relative_to(folder).parts):
            archive.write(file, file.relative_to(folder.parent))
ZIP
ICONSET_PATH="$BUILD_DIR/AppIcon.iconset"
mkdir -p "$ICONSET_PATH"
for icon_size in 16 32 128 256 512; do
    sips -z "$icon_size" "$icon_size" "$PROJECT_ROOT/assets/app-icon/app-icon-v2.png" --out "$ICONSET_PATH/icon_${icon_size}x${icon_size}.png" >/dev/null
    retina_size=$((icon_size * 2))
    sips -z "$retina_size" "$retina_size" "$PROJECT_ROOT/assets/app-icon/app-icon-v2.png" --out "$ICONSET_PATH/icon_${icon_size}x${icon_size}@2x.png" >/dev/null
done
iconutil -c icns "$ICONSET_PATH" -o "$APP_PATH/Contents/Resources/AppIcon.icns"
cat > "$APP_PATH/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>PresenterPointer</string>
<key>CFBundleIdentifier</key><string>io.github.tao-of-sailing.followpointer</string>
<key>CFBundleName</key><string>随指而行</string>
<key>CFBundleDisplayName</key><string>随指而行</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>2.4.4</string>
<key>CFBundleVersion</key><string>24</string>
<key>LSMinimumSystemVersion</key><string>13.0</string>
<key>LSUIElement</key><true/>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
codesign --force --sign - "$APP_PATH"
print -r -- "$APP_PATH"
