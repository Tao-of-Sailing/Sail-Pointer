<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Tao-of-Sailing/Tao-of-Sailing/main/assets/banners/banner-sail-pointer-dark.png" />
    <source media="(prefers-color-scheme: light)" srcset="https://raw.githubusercontent.com/Tao-of-Sailing/Tao-of-Sailing/main/assets/banners/banner-sail-pointer-light.png" />
    <img alt="Sail-Pointer · 航道 Tao.S" src="https://raw.githubusercontent.com/Tao-of-Sailing/Tao-of-Sailing/main/assets/banners/banner-sail-pointer-light.png" width="100%" />
  </picture>
</p>

# Sail-Pointer

**A native macOS mouse companion and pointer spotlight (`随指而行`) with click-through overlays, four animated characters, 15 modifier-key combinations, and a DIY skin workshop.**

Built in pure Swift / AppKit with zero third-party packages and zero external network requests. Try the interactive UI replica in your browser or download the native macOS build:

- **Interactive Web Replica:** **[https://tao-of-sailing.github.io/Sail-Pointer/](https://tao-of-sailing.github.io/Sail-Pointer/)** *(browser canvas preview only; desktop-wide overlays run in the native macOS app)*
- **macOS Pre-Release (`v2.4.4`, ad-hoc signed):** **[GitHub Releases](https://github.com/Tao-of-Sailing/Sail-Pointer/releases)**

[![航道 Tao.S](https://img.shields.io/badge/%E8%88%AA%E9%81%93-Tao.S-C88A3B?style=flat-square&labelColor=1D2F38)](https://github.com/Tao-of-Sailing)
[![License: Apache-2.0](https://img.shields.io/badge/License-Apache--2.0-586B72?style=flat-square&labelColor=1D2F38)](LICENSE)
[![macOS 13.0+](https://img.shields.io/badge/macOS-13.0%2B_Swift_AppKit-5C95A8?style=flat-square&labelColor=1D2F38)](#build-from-source--verify)
[![Interactive Preview](https://img.shields.io/badge/Demo-Browser_Replica-5C95A8?style=flat-square&labelColor=1D2F38)](https://tao-of-sailing.github.io/Sail-Pointer/)

**English** | [简体中文](README.zh-CN.md)

---

![Animated 5-second walkthrough of Sail-Pointer v2.4.4 showing Captain A'du movement, click salute ripple, and scroll poses](docs/demo-sail-pointer.gif)

*5-second v2.4.4 AppKit walkthrough (`0–1s` Captain A'du → `1–2s` move & turn → `2–3s` click salute & ripple → `3–4s` scroll up → `4–5s` scroll down). Static v2.4.4 views: [English Light](docs/screenshots/settings-en-light.png) · [English Dark](docs/screenshots/settings-en-dark.png) · [Chinese Light](docs/screenshots/settings-macos.png) · [DIY Skin Workshop](docs/screenshots/workshop-en.png).*

---

## Why I Built This

I needed a simple pointer laser while presenting documents in an afternoon seminar. Checking existing Mac utilities over lunch, every tool I looked at was paid — so I teamed up with an LLM during my lunch break to build the first working prototype, and kept refining it afterward into a calm, local-first native macOS companion.

---

## What It Does & Engineering Highlights

1. **Click-through AppKit overlay that preserves the native cursor:** Draws floating highlights, ripples, and companion characters above windows (`ignoresMouseEvents = true`, `nonactivatingPanel`) while keeping the system cursor and exact click hotspot unobscured.
2. **Unified motion & idle engine across four built-in companions:** Captain A'du, Chubby Whale, Snowball Cat, and Pudding Hamster share movement facing, left/right click poses, up/down scroll tilt (respecting macOS natural scrolling), and 8 non-repeating random idles (`3s` idle delay, `8–15s` intervals, interrupted immediately on any input).
3. **DIY Skin Workshop & 15 modifier-key combinations:** Import a single transparent PNG (`32–2048 px`) or a 3-sheet `2×2` 12-pose folder (`512–2048 px`), with atomic persistence in `~/Library/Application Support/随指而行/Skins`, pinning to home slots, safe replacement/deletion, and 15 non-empty modifier chords across **Highlighter**, **Laser**, and **Spotlight**.

| You Provide | What Sail-Pointer Produces |
| --- | --- |
| Mouse location, left/right clicks, scroll wheel, modifier keys (`⌃`/`⌥`/`⌘`/`⇧`) | Transparent, mouse-passthrough overlays (`Pointer Focus`, `Click Ripples`, `Highlighter`, `Laser`, `Spotlight`) and companion animations without replacing the OS cursor or recording keystrokes/screen |
| Optional single transparent PNG (`≤ 16 MiB`) or 3-sheet `2×2` folder | Validated custom companion skin persisted locally in `Application Support` (survives app updates; single PNGs apply sway/turn/click/scroll motion without synthesizing new poses) |

**Scope & Honesty Notes:**
- Runs strictly offline on macOS (`13.0+`) with zero third-party Swift/Python libraries and zero telemetry.
- There is no frame-by-frame skeletal editor, cloud sync, or Windows/Linux runtime (Windows `C#/.NET/WPF` is noted in [docs/路线图.md](docs/路线图.md) solely as an unverified future candidate).
- The [GitHub Pages site](https://tao-of-sailing.github.io/Sail-Pointer/) is a pure-static browser simulation of the Settings UI, Workshop single-PNG preview, and physics engine; desktop-wide overlays require the native macOS app.

---

## Download, First Launch & Operating Guide

For full step-by-step usage details in English, see [docs/GUIDE.en.md](docs/GUIDE.en.md) (Chinese guide: [docs/使用说明.md](docs/使用说明.md) · [docs/DIY皮肤使用说明.md](docs/DIY皮肤使用说明.md)).

### 1. Installing the Pre-built Release (Ad-hoc Signed)

1. Download `Sail-Pointer-2.4.4-macos-arm64-adhoc.zip` (Apple Silicon) or `Sail-Pointer-2.4.4-macos-x86_64-adhoc.zip` (Intel CI cross-build, not yet hardware-tested) from **[GitHub Releases](https://github.com/Tao-of-Sailing/Sail-Pointer/releases)** and optionally verify its `.sha256` checksum:
   ```zsh
   shasum -a 256 -c Sail-Pointer-2.4.4-macos-arm64-adhoc.zip.sha256
   ```
2. Unzip the archive, quit any older version if running, and drag `随指而行.app` into `/Applications`.
3. **First-launch Gatekeeper step (Important):** Pre-built ZIPs use a local **ad-hoc** signature (`codesign --sign -`) with **no Developer ID certificate or Apple notarization**. On first open, macOS Gatekeeper will show a warning:
   - Click **Cancel** (do **not** disable system-wide Gatekeeper).
   - Open **System Settings → Privacy & Security**, scroll down to the blocked app notice, and click **Open Anyway** (see [Apple's official guide](https://support.apple.com/en-us/102445)).

### 2. Daily Controls & Shortcuts

| Control | Behavior |
| --- | --- |
| **Menu Bar Sail Icon** | Always stays visible at the top macOS menu bar to switch skins, toggle Focus/Ripples/Modifiers, open Settings or Skin Workshop, or quit. |
| **Dock Icon Visibility** | Appears automatically while Settings or Skin Workshop is open or minimized; hides cleanly when all windows close while overlays keep running. |
| **`⌘ W` / `⌘ Q`** | When a window is frontmost, `Command + W` closes that window; `Command + Q` exits the app completely. |
| **`⌘ ⇧ ⌥ H`** | Global hotkey (Carbon) to pause or resume all effects; if another app occupies this shortcut, toggle via the menu bar sail icon. |
| **Default Modifier Effects** | Hold `Control` (Highlighter), `Option` (Laser), or `Command` (Spotlight) while moving the mouse; click **Configure…** in Settings to rebind across 15 non-empty modifier combinations or unbind. |
| **Language Switch** | Defaults to macOS system language (`English` / `简体中文`); switch anytime in **About → Language**. |

**Permissions & Migration Notes:**
- The app observes mouse events and registers its global Carbon hotkey without proactively requesting Screen Recording, Input Monitoring, or Accessibility prompts. Check macOS privacy settings only if the OS explicitly prompts on your version.
- Uses canonical bundle ID `io.github.tao-of-sailing.followpointer`. First launch migrates preferences from older internal test domains only if the new domain does not exist yet (never overwrites existing preferences). Custom skins are stored in `~/Library/Application Support/随指而行/Skins`.

---

## Build from Source & Verify

No third-party Swift or Python dependencies are required. Requires macOS, Xcode Command Line Tools (`xcrun swiftc`, `sips`, `iconutil`, `codesign`), system `zsh`, and Python 3.9+.

```zsh
# 1. Portable source & asset integrity check (macOS / Linux; or `py -3 scripts/verify.py` on Windows)
python3 scripts/verify.py

# 2. Compile macOS app bundle (ad-hoc signed, relative paths, minOS 13.0)
./scripts/build.sh

# 3. Run logic, bundle-resource, and AppKit self-tests
./scripts/test.sh

# 4. Package local ZIP + SHA-256 (optional)
./scripts/package.sh

# 5. Launch built app (quit any running copy with the same bundle ID first)
open dist/.build/随指而行.app
```

> **Windows / Linux note:** Running `py -3 scripts/verify.py` on Windows only verifies source/asset integrity; it cannot build or execute this Swift/AppKit macOS application.

### Verification Status Matrix

Full baseline logs, historical checks, and unverified items are documented in [docs/VALIDATION.md](docs/VALIDATION.md).

| Target / Environment | Verification Status | Scope & Notes |
| --- | --- | --- |
| **macOS 26.6 (`arm64`, Swift 6.3.3)** | **Verified locally (`v2.4.4`)** | `build.sh`, `test.sh` (`--logic`, `--resources`, `--desktop`), `package.sh`, `verify.py`, `audit_repo.py`, clean-room temp-dir build, and bilingual AppKit UI rendering |
| **macOS `x86_64` (Intel)** | **Cross-compiled & CI-built; untested on Intel hardware** | `ARCH=x86_64` build & resource checks pass locally; GitHub Actions `macos-15-intel` builds artifact; real Intel Mac desktop interaction unverified |
| **macOS 13.0–15.x / Multi-DPI / Fullscreen** | **Unverified on target OS versions** | `LSMinimumSystemVersion = 13.0` sets the deployment target; historical 2.4.3/2.4.4 physical keyboard & menu-bar tests ran on the maintainer's primary Apple Silicon Mac |
| **Browser Interactive Replica (`site/`)** | **Verified in Chrome Headless & live Pages** | Pure-static HTML/Canvas replica (`0` external requests); simulation-only inside browser viewport |
| **Windows / Linux** | **Not supported** | Source package check `verify.py` runs in Python 3.9+; no desktop implementation exists |

---

## License, Brand Marks & Third-Party Notices

- **Code & Built-in Character/Wave Assets ([LICENSE](LICENSE) · [NOTICE](NOTICE)):** Licensed under the **Apache License 2.0** (`Copyright 2026 Tao-of-Sailing (航道 Tao.S)`). Covers Swift source code, tests, scripts, web preview files, documentation, and the four built-in character/wave asset sets (`whale`, `captain`, `white-cat`, `hamster`, `preview-waves.png`).
- **Brand Identity Retained (All Rights Reserved):** Under Apache-2.0 Section 6, no trademark or brand redistribution rights are granted in `航道 Tao.S` / `Tao.S` names, `L1` twin-sail mark, `Z1` Shuowen seal, `signature*.png`, brand signature marks inside `app-icon-v2.png`, or repository banners.
- **Provenance & Third-Party Notices:** See [ASSET_PROVENANCE.md](ASSET_PROVENANCE.md), [NOTICE.md](NOTICE.md), and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) (early Bibata `GPL-3.0` & Phinger `CC-BY-SA-4.0` cursor reference metadata — no SVGs bundled; `SIL OFL 1.1` attributions for banner/seal open-source typefaces).

<details>
<summary><b>Repository Structure</b></summary>

```text
Sail-Pointer/
├── Sources/                     # Swift/AppKit app sources (WhaleLife, ModifierBindings, SkinLibrary, L10n, UI)
├── Tests/                       # Logic & SkinLibrary test suites
├── assets/                      # 14 runtime PNGs, runtime-files.txt & theme reference notices (no SVGs)
├── docs/                        # Bilingual guides, VALIDATION.md, screenshots & demo-sail-pointer*.gif
├── scripts/                     # build.sh, test.sh, package.sh, verify.py, check-bundle.py, prepare-source.py
├── site/                        # Pure-static GitHub Pages interactive replica (index.html, styles.css, app.js, assets/)
├── .github/workflows/           # macos.yml (arm64 + x86_64 CI) & pages.yml (Pages deploy)
├── README.md / README.zh-CN.md  # Bilingual homepages
├── LICENSE / NOTICE / NOTICE.md # Apache-2.0 + brand mark boundary
├── ASSET_PROVENANCE.md          # Per-asset origin & licensing table
└── THIRD_PARTY_NOTICES.md       # Upstream theme reference notices & SIL OFL 1.1 font credits
```

</details>

---

<table width="100%">
  <tr>
    <td align="left" valign="middle">
      <a href="https://github.com/Tao-of-Sailing">
        <picture>
          <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Tao-of-Sailing/Tao-of-Sailing/main/assets/logo/logo-icon-inverse.svg" />
          <source media="(prefers-color-scheme: light)" srcset="https://raw.githubusercontent.com/Tao-of-Sailing/Tao-of-Sailing/main/assets/logo/logo-icon.svg" />
          <img alt="航道 Tao.S" src="https://raw.githubusercontent.com/Tao-of-Sailing/Tao-of-Sailing/main/assets/logo/logo-icon.svg" width="26" align="absmiddle" />
        </picture>
      </a>
      &nbsp;<strong>航道 Tao.S</strong> · 顺风轻舵，自然而为。 · <em>Light on the helm, moving with the wind.</em>
    </td>
    <td align="right" valign="middle" width="210">
      <a href="https://github.com/Tao-of-Sailing">
        <picture>
          <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Tao-of-Sailing/Tao-of-Sailing/main/assets/signature/signature-inverse.svg" />
          <source media="(prefers-color-scheme: light)" srcset="https://raw.githubusercontent.com/Tao-of-Sailing/Tao-of-Sailing/main/assets/signature/signature-primary.svg" />
          <img alt="Tao.S 航道签名" src="https://raw.githubusercontent.com/Tao-of-Sailing/Tao-of-Sailing/main/assets/signature/signature-primary.svg" width="184" />
        </picture>
      </a>
    </td>
  </tr>
</table>
