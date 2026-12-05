#!/bin/zsh
set -euo pipefail
PROJECT_ROOT="${0:A:h:h}"
BUILD_DIR="${BUILD_DIR:-$PROJECT_ROOT/dist}"
APP_PATH="$BUILD_DIR/.build/随指而行.app"
MODE="${1:---all}"
case "$MODE" in --all|--logic|--resources|--desktop) ;; *) print -u2 -- "Usage: $0 [--all|--logic|--resources|--desktop]"; exit 2 ;; esac
TEST_DIR="$(mktemp -d)"
trap 'rm -rf "$TEST_DIR"' EXIT
if [[ "$MODE" == --all || "$MODE" == --logic ]]; then
    xcrun swiftc -module-cache-path "$BUILD_DIR/.module-cache" -framework AppKit "$PROJECT_ROOT/Sources/ModifierBindings.swift" "$PROJECT_ROOT/Sources/WhaleLife.swift" "$PROJECT_ROOT/Tests/main.swift" -o "$TEST_DIR/WhaleLifeTests"
    "$TEST_DIR/WhaleLifeTests"
fi
if [[ "$MODE" == --all || "$MODE" == --resources ]]; then
    python3 "$PROJECT_ROOT/scripts/check-bundle.py" "$APP_PATH"
fi
if [[ "$MODE" == --all || "$MODE" == --desktop ]]; then
    xcrun swiftc -module-cache-path "$BUILD_DIR/.module-cache" -framework AppKit "$PROJECT_ROOT/Sources/SkinLibrary.swift" "$PROJECT_ROOT/Tests/LibraryTests.swift" -o "$TEST_DIR/SkinLibraryTests"
    "$TEST_DIR/SkinLibraryTests" "$APP_PATH/Contents/Resources/SkinTemplate.zip"
    "$APP_PATH/Contents/MacOS/PresenterPointer" --self-test
    /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -u "$APP_PATH"
fi
