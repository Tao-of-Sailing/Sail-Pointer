# Sail-Pointer Operating & DIY Skin Guide

This guide covers daily operation, Gatekeeper first-launch steps, and creating custom skins for **Sail-Pointer (`随指而行`, v2.4.5)**.

---

## 1. Launching & First-Time Gatekeeper Steps

1. **Pre-built Release ZIP:**
   - Download `Sail-Pointer-2.4.5-macos-arm64-adhoc.zip` (Apple Silicon M1–M4+) or `Sail-Pointer-2.4.5-macos-x86_64-adhoc.zip` (Intel experimental CI build) from [Releases v2.4.5](https://github.com/Tao-of-Sailing/Sail-Pointer/releases/tag/v2.4.5) and unzip it. Check your chip via ** → About This Mac**.
   - Quit any running older instance before dragging `随指而行.app` into `/Applications`.
2. **Ad-hoc Signature & Gatekeeper:**
   - Pre-built ZIPs are signed locally with `codesign --sign -` (ad-hoc signature) and do **not** have a paid Apple Developer ID signature or Apple notarization.
   - If macOS blocks the first launch: click **Cancel**, open **System Settings → Privacy & Security**, scroll to the blocked notice for `随指而行.app`, and click **Open Anyway** ([Apple official instructions](https://support.apple.com/en-us/102445)). Never disable system-wide Gatekeeper.
3. **Building Locally from Source:**
   - Run `./scripts/build.sh` and `open dist/.build/随指而行.app` (requires Xcode Command Line Tools).

---

## 2. Menu Bar, Dock & Keyboard Shortcuts

- **Top Menu Bar Sail Icon:** Stays persistent even when all windows are closed. Click it to pause/resume effects, toggle Pointer Focus / Click Ripples / Modifier Effects, switch companion skins, open **Appearance & Settings**, open **Skin Workshop**, or quit.
- **Dynamic Dock Icon:** Shown when **Appearance & Settings** or **Skin Workshop** is open or minimized; hidden automatically when all windows close while desktop overlays remain active.
- **`Command + W`:** Closes the active front window (effects keep running).
- **`Command + Q`:** Quits the application completely.
- **`Command + Shift + Option + H`:** Global hotkey to pause or resume all overlays (if occupied by another app, use the menu bar sail icon).

---

## 3. Effects, Companions & Modifier Keys

- **Home Skin Slots:** Shows **None** plus 2 pinned companions (default: **Captain A'du** and **Chubby Whale**). Click **More Skins** to reveal **Snowball Cat**, **Pudding Hamster**, any imported custom skins, and the **DIY Custom** button at the end (clicking DIY opens Skin Workshop without changing or marking your selected skin).
- **Motion Priority & Idles:** Click poses take priority over scrolling, scrolling over movement, and movement over idle. After 3 seconds without input, companions trigger one of 8 non-repeating idle animations every 8–15 seconds; any mouse move, click, or scroll interrupts idle immediately.
- **Modifier Effects:** Default bindings are `Control` (Highlighter), `Option` (Laser), and `Command` (Spotlight). Click **Configure…** to assign any of the 15 non-empty chords of `Control` / `Option` / `Command` / `Shift` or select **Unbound**. Exact chord match is enforced so single keys do not fire when a multi-key chord is set. Key monitoring never intercepts normal OS input.
- **Appearance Options:** Highlight palette (`Amber`, `Teal`, `Magenta`), Halo Diameter (`40–140 pt`), Fill Opacity (`5%–40%`), and a quick shortcut to macOS **System Pointer Settings** for enlarging or recoloring the OS cursor.

---

## 4. Custom DIY Skins (`Skin Workshop`)

Open via **More Skins → DIY Custom** or **Menu Bar → Skin Workshop…**.

### Option A: Single Transparent PNG
- Dimensions: `32–2048 px` width and height, `≤ 16 MiB`, transparent background recommended (~10% transparent padding).
- Single PNGs receive smooth horizontal facing turns, gentle tilt, click bounce, and scroll tilt, without synthesizing new facial expressions or limbs.

### Option B: Full 12-Pose Sheet Folder
1. Click **Save Template…** in Skin Workshop to export `Sail-Pointer-Skin-Template.zip` (generated locally inside the app bundle).
2. Edit the 3 matching square `2×2` PNG sheets (`basic.png`, `idle-1.png`, `idle-2.png` — even side lengths `512–2048 px`, recommended `1024×1024`, non-empty character inside every cell, no grid lines or text drawn inside):
   - `basic.png`: Top-Left = Default/Move, Top-Right = Click, Bottom-Left = Scroll Up, Bottom-Right = Scroll Down.
   - `idle-1.png`: Idle 1–4 (Top-Left, Top-Right, Bottom-Left, Bottom-Right).
   - `idle-2.png`: Idle 5–8 (Top-Left, Top-Right, Bottom-Left, Bottom-Right).
3. Click **Import 12-Pose Folder…** and select the folder directly containing all three files (not a ZIP).
4. Saved custom skins live in `~/Library/Application Support/随指而行/Skins` using UUID folders, so moving your source PNGs or upgrading the app preserves your library. You can rename, replace artwork, delete, or pin up to 2 skins to the home row.
