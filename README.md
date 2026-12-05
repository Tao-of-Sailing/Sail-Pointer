<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Tao-of-Sailing/Tao-of-Sailing/main/assets/banners/banner-sail-pointer-dark.png" />
    <source media="(prefers-color-scheme: light)" srcset="https://raw.githubusercontent.com/Tao-of-Sailing/Tao-of-Sailing/main/assets/banners/banner-sail-pointer-light.png" />
    <img alt="Sail-Pointer · 航道 Tao.S" src="https://raw.githubusercontent.com/Tao-of-Sailing/Tao-of-Sailing/main/assets/banners/banner-sail-pointer-light.png" width="100%" />
  </picture>
</p>

# Sail-Pointer

**Make your cursor easy to follow — with a companion of your own.**

**Sail-Pointer (`随指而行`)** is a lightweight, offline macOS pointer companion and presentation spotlight built in Swift / AppKit with zero third-party packages:

- **Audience sees every click and point clearly:** Focus ring, click ripples, and hold-key **Highlighter**, **Laser**, and **Spotlight** over any document without hijacking focus or clicks.
- **Four reactive companions + your own PNG:** Captain A'du, Chubby Whale, Snowball Cat, and Pudding Hamster react to movement, clicks, scroll direction, and 8 idle behaviors — or drop in any transparent PNG.
- **Try live or download:** **[Interactive Browser Preview](https://tao-of-sailing.github.io/Sail-Pointer/)** *(canvas preview only; desktop overlays run in the native macOS app)* · **[Download v2.4.5 (Ad-hoc Signed)](https://github.com/Tao-of-Sailing/Sail-Pointer/releases/tag/v2.4.5)**

[![航道 Tao.S](https://img.shields.io/badge/%E8%88%AA%E9%81%93-Tao.S-C88A3B?style=flat-square&labelColor=1D2F38)](https://github.com/Tao-of-Sailing)
[![License: Apache-2.0](https://img.shields.io/badge/License-Apache--2.0-586B72?style=flat-square&labelColor=1D2F38)](LICENSE)
[![macOS 13.0 build](https://img.shields.io/badge/macOS-13.0_build_target-5C95A8?style=flat-square&labelColor=1D2F38)](#build-from-source--verify)
[![Interactive Preview](https://img.shields.io/badge/Demo-Browser_Replica-5C95A8?style=flat-square&labelColor=1D2F38)](https://tao-of-sailing.github.io/Sail-Pointer/)

**English** | [简体中文](README.zh-CN.md)

---

![10-second AppKit slide-overlay walkthrough showing click-through checkbox toggling, Control highlighter, Option laser, Command spotlight, and Menu Bar sail pause](docs/demo-desktop-en.gif)

*10-second AppKit slide-overlay walkthrough (`0–2s` smooth follow → `2–3.5s` click-through checkbox → `3.5–5.5s` `^` Highlighter → `5.5–7.5s` `⌥` Laser → `7.5–9s` `⌘` Spotlight → `9–10s` Menu Bar pause). Programmatically rendered using Sail-Pointer's native AppKit drawing engine above a sample seminar document ([Settings Preview GIF](docs/demo-sail-pointer.gif) · [English Light](docs/screenshots/settings-en-light.png) · [English Dark](docs/screenshots/settings-en-dark.png) · [DIY Workshop](docs/screenshots/workshop-en.png)).*

---

## Why I Built This

I needed a simple pointer laser while presenting documents in an afternoon seminar. Searching common Mac lists over lunch, the utilities I ran into were paid — so I teamed up with an LLM over my lunch break to write the first working version, and kept refining it afterward into a quiet, local-first native macOS tool.

---

## Engineering Highlights & Architecture

1. **Click-through AppKit overlay (`ignoresMouseEvents = true`, `nonactivatingPanel`):** Draws highlights, ripples, and companion sprites above windows while keeping the OS cursor and true click point unobscured.
2. **Unified motion & idle scheduler across four built-in characters:** Movement heading, click poses, up/down scroll tilt (respecting natural scroll), and 8 non-repeating random idles (`3s` delay, `8–15s` cadence, immediate input interruption).
3. **DIY Skin Workshop & 15 modifier-key combinations:** Import single transparent PNGs (`32–2048 px`, `≤ 16 MiB`) or `2×2` 12-pose folders (`512–2048 px`), persisted atomically under `~/Library/Application Support/随指而行/Skins` with home-slot pinning, safe replacement/deletion, and 15 non-empty modifier chords across **Highlighter**, **Laser**, and **Spotlight**.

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

### 1. Choose Your Mac Build (`v2.4.5`, Ad-hoc Signed)

Not sure which Mac chip you have? Click the **Apple icon () → About This Mac**: `M1` / `M2` / `M3` / `M4+` uses Apple Silicon; `Core i5/i7/i9` uses Intel. Build target is `macOS 13.0+` (see tested systems in the Verification Matrix below).

| Your Mac | Download (`v2.4.5`) | Verification Status |
| --- | --- | --- |
| **Apple Silicon (`M1` / `M2` / `M3` / `M4+`)** | **[`Sail-Pointer-2.4.5-macos-arm64-adhoc.zip`](https://github.com/Tao-of-Sailing/Sail-Pointer/releases/download/v2.4.5/Sail-Pointer-2.4.5-macos-arm64-adhoc.zip)** | Recommended · Locally verified + CI |
| **Intel Mac (`x86_64`)** | **[`Sail-Pointer-2.4.5-macos-x86_64-adhoc.zip`](https://github.com/Tao-of-Sailing/Sail-Pointer/releases/download/v2.4.5/Sail-Pointer-2.4.5-macos-x86_64-adhoc.zip)** | Experimental · CI cross-built & tested (`--logic`, `--resources`), not yet verified on physical Intel Mac |

1. Download the archive (and matching `.sha256` from **[Release v2.4.5](https://github.com/Tao-of-Sailing/Sail-Pointer/releases/tag/v2.4.5)**) and verify checksums if desired:
   ```zsh
   shasum -a 256 -c Sail-Pointer-2.4.5-macos-arm64-adhoc.zip.sha256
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
| **macOS 26.6 (`arm64`, Swift 6.3.3)** | **Verified locally (`v2.4.5`)** | `build.sh`, `test.sh` (`--logic`, `--resources`, `--desktop`), UTF-8 ZIP `package.sh` + `ditto` unpack verification, `verify.py`, and `audit_repo.py` |
| **macOS `x86_64` (Intel)** | **Cross-compiled & CI-built; untested on Intel hardware** | Local `ARCH=x86_64` build & resource checks + GitHub Actions `macos-15-intel` (`--logic`, `--resources`); physical Intel desktop unverified |
| **macOS 13.0–15.x / Multi-DPI / Fullscreen** | **Build target only (`LSMinimumSystemVersion = 13.0`)** | Physical keyboard `⌘W`/`⌘Q` & menu-bar tests ran on the maintainer's primary Apple Silicon Mac in 2.4.3/2.4.4; older macOS versions remain unverified |
| **Browser Interactive Replica (`site/`)** | **Verified in Chrome CDP & live Pages** | Pure-static canvas replica with non-blocking asset loading, `Escape` modal navigation, and `textContent` table safety |
| **Windows / Linux** | **Not supported** | `python3 scripts/verify.py` validates source integrity on Python 3.9+; no Windows/Linux desktop runtime exists |

---

## License, Brand Marks & Third-Party Notices

- **Code & Built-in Character/Wave Assets ([LICENSE](LICENSE) · [NOTICE](NOTICE)):** Licensed under the **Apache License 2.0** (`Copyright 2026 Tao-of-Sailing (航道 Tao.S)`). Covers Swift source code, tests, scripts, web preview files, documentation, and the four built-in character/wave asset sets (`whale-design`, `captain-design`, `white-cat-concepts`, `hamster-design`, `preview-waves.png`).
- **Brand Policy & Marks Retained (All Rights Reserved):** Under Apache-2.0 Section 6 and [NOTICE](NOTICE), `航道 Tao.S` / `Tao.S` names, `L1`, `Z1`, `signature*.png`, brand marks in `app-icon-v2.png`, and banners remain All Rights Reserved. Compiling official unmodified source, taking tutorial/review screenshots, or mirroring official binaries is permitted; modified forks distributed externally must remove brand signatures/seals and replace app names/icons.
- **Provenance & Third-Party Notices:** See [ASSET_PROVENANCE.md](ASSET_PROVENANCE.md), [NOTICE.md](NOTICE.md), and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) (Bibata `GPL-3.0` & Phinger `CC-BY-SA-4.0` cursor reference metadata — no SVGs bundled; `SIL OFL 1.1` attributions for banner/seal open-source typefaces).

<details>
<summary><b>Repository Structure</b></summary>

```text
Sail-Pointer/
├── Sources/                     # Swift/AppKit app sources (WhaleLife, ModifierBindings, SkinLibrary, L10n, UI)
├── Tests/                       # Logic & SkinLibrary test suites
├── assets/                      # 14 runtime PNGs (whale-design, captain-design, white-cat-concepts, hamster-design, follow-pointer-design, app-icon)
├── docs/                        # Bilingual guides, VALIDATION.md, screenshots & demo-*.gif walkthroughs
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
