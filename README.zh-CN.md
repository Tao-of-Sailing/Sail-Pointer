<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Tao-of-Sailing/Tao-of-Sailing/main/assets/banners/banner-sail-pointer-dark.png" />
    <source media="(prefers-color-scheme: light)" srcset="https://raw.githubusercontent.com/Tao-of-Sailing/Tao-of-Sailing/main/assets/banners/banner-sail-pointer-light.png" />
    <img alt="Sail-Pointer · 航道 Tao.S" src="https://raw.githubusercontent.com/Tao-of-Sailing/Tao-of-Sailing/main/assets/banners/banner-sail-pointer-light.png" width="100%" />
  </picture>
</p>

# Sail-Pointer

**让演示更清楚，让鼠标有个自己的小伙伴。**

**随指而行（Sail-Pointer）** 是一款轻量、纯离线运行的 macOS 指针伙伴与演示高亮应用，纯 Swift / AppKit 编写，零第三方包依赖：

- **观众跟得清每次点击与指示：** 在文档、PPT 或软件界面上方叠加聚焦光圈、点击波纹以及按住触发的**荧光笔**、**激光笔**与**聚光灯**，不抢焦点、不遮挡准确落点。
- **四款动态伙伴 + 支持换入你的 PNG：** 船长阿渡、肥鱼鲸鲸、小白喵喵、鼠鼠布丁随移动转向、点击动作、滚轮翻页与 8 种随机待机灵动响应；也支持直接导入自己的透明 PNG。
- **在线试玩与客户端下载：** **[网页交互复刻预览](https://tao-of-sailing.github.io/Sail-Pointer/)** *（仅网页画布模拟；跨应用桌面浮层需下载 Mac 版）* · **[下载 v2.4.5（ad-hoc 签名）](https://github.com/Tao-of-Sailing/Sail-Pointer/releases/tag/v2.4.5)**

[![航道 Tao.S](https://img.shields.io/badge/%E8%88%AA%E9%81%93-Tao.S-C88A3B?style=flat-square&labelColor=1D2F38)](https://github.com/Tao-of-Sailing)
[![License: Apache-2.0](https://img.shields.io/badge/License-Apache--2.0-586B72?style=flat-square&labelColor=1D2F38)](LICENSE)
[![macOS 13.0 构建目标](https://img.shields.io/badge/macOS-13.0_%E6%9E%84%E5%BB%BA%E7%9B%AE%E6%A0%87-5C95A8?style=flat-square&labelColor=1D2F38)](#从源码构建与验证)
[![Interactive Preview](https://img.shields.io/badge/Demo-Browser_Replica-5C95A8?style=flat-square&labelColor=1D2F38)](https://tao-of-sailing.github.io/Sail-Pointer/)

[English](README.md) | **简体中文**

---

![10 秒中文讨论会幻灯片叠加演练：点击穿透选中复选框、Control 荧光笔、Option 激光笔、Command 聚光灯与菜单栏暂停](docs/demo-desktop-zh.gif)

*10 秒 AppKit 文档叠加演练（`0–2 秒` 伴随走位 → `2–3.5 秒` 点击穿透复选框 → `3.5–5.5 秒` `^` 荧光笔 → `5.5–7.5 秒` `⌥` 激光笔 → `7.5–9 秒` `⌘` 聚光灯 → `9–10 秒` 菜单栏暂停）。采用 Sail-Pointer 原生 AppKit 绘制引擎在示例讨论会文档上方程序渲染（非实机全局 `screencapture` 录屏；[中文设置预览动图](docs/demo-sail-pointer-zh.gif) · [中文浅色](docs/screenshots/settings-macos.png) · [英文浅色](docs/screenshots/settings-en-light.png) · [英文深色](docs/screenshots/settings-en-dark.png) · [DIY 皮肤工坊](docs/screenshots/workshop-en.png)）。*

---

## 缘起

那天下午的讨论会要展示文档，需要用到鼠标激光笔和指针高亮功能。中午搜了一圈常见榜单上的工具，看到的多数都要收费，于是灵机一动借着大模型在午休时间做出了第一版原型；后来又一点点打磨成了现在这个轻量、零付费、保留原生指针手感的桌面小工具。

---

## 核心特性与工程亮点

1. **穿透浮层，保留系统指针与真实点击点：** 通过 AppKit 透明无激活浮层（`ignoresMouseEvents = true`、`nonactivatingPanel`）在窗口上方绘制高亮与角色，不替换系统光标，不截获点击，也不遮挡准确落点。
2. **四款角色共用运动与随机待机调度：** 船长阿渡、肥鱼鲸鲸、小白喵喵、鼠鼠布丁共用移动转身、点击动作、上下滚动（适配自然滚动方向）与 8 种不相邻重复的随机待机（静止 3 秒触发，间隔 8–15 秒，任何输入立即打断）。
3. **本地 DIY 皮肤工坊与 15 种修饰键组合：** 支持导入单张透明 PNG（`32–2048 px`，`≤ 16 MiB`）或三张 `2×2` 12 姿势图集文件夹（`512–2048 px`），资源原子写入 `~/Library/Application Support/随指而行/Skins`（更新应用不丢失），支持首页固定、改名、替换、删除与失败回滚；`Control`、`Option`、`Command`、`Shift` 共 15 种非空组合键可精确匹配、防冲突绑定到**荧光笔**、**激光笔**与**聚光灯**。

| 你提供 | 随指而行输出 |
| --- | --- |
| 鼠标位置、左右点击、滚轮、修饰键（`⌃`/`⌥`/`⌘`/`⇧`） | 穿透鼠标的置顶指针聚焦环、点击波纹、荧光笔／激光笔／聚光灯与角色动画；不替换原生指针、不录屏、不记录键盘输入 |
| 可选单张透明 PNG（`≤ 16 MiB`）或三张 `2×2` 动作文件夹 | 持久化保存在本地应用支持目录的自定义角色皮肤（单图使用通用轻摆与缩放，不会自动生成眨眼等新造型） |

**诚实边界说明：**
- 应用在 macOS（`13.0+`）纯本地离线运行，无第三方 Swift/Python 依赖，无任何遥测。
- 当前不含逐帧骨骼动画编辑器、云端同步，也不支持 Windows 或 Linux（[路线图](docs/路线图.md) 中的 Windows `C#/.NET/WPF` 仅为未来候选）。
- [网页交互复刻预览](https://tao-of-sailing.github.io/Sail-Pointer/) 仅在浏览器画布内复刻界面与物理效果，无法替代原生 AppKit 的跨应用桌面穿透浮层。

---

## 下载、首次打开与操作说明

完整指南请见 [docs/使用说明.md](docs/使用说明.md) 与 [docs/DIY皮肤使用说明.md](docs/DIY皮肤使用说明.md)（英文操作指南见 [docs/GUIDE.en.md](docs/GUIDE.en.md)）。

### 1. 选择对应的 Mac 版本（`v2.4.5`，ad-hoc 本地签名）

不确定自己的 Mac 是哪种芯片？点击屏幕左上角 **苹果图标（）→ 关于本机**：`M1 / M2 / M3 / M4+` 选 **Apple 芯片**；`Core i5 / i7 / i9` 选 **Intel 芯片**。构建目标为 `macOS 13.0+`（具体实测覆盖见下方验证表）。

| 你的 Mac | 直接下载（`v2.4.5`） | 实测状态 |
| --- | --- | --- |
| **Apple 芯片（`M1` / `M2` / `M3` / `M4+`）** | **[`Sail-Pointer-2.4.5-macos-arm64-adhoc.zip`](https://github.com/Tao-of-Sailing/Sail-Pointer/releases/download/v2.4.5/Sail-Pointer-2.4.5-macos-arm64-adhoc.zip)** | 推荐 · M 系列 Mac 本机 + CI 验证通过 |
| **Intel 芯片（`x86_64`）** | **[`Sail-Pointer-2.4.5-macos-x86_64-adhoc.zip`](https://github.com/Tao-of-Sailing/Sail-Pointer/releases/download/v2.4.5/Sail-Pointer-2.4.5-macos-x86_64-adhoc.zip)** | 实验交叉构建 · CI 逻辑与资源检查通过，尚未在 Intel 真机实测 |

1. 下载安装包与对应的 `.sha256`（全部附件见 **[Release v2.4.5](https://github.com/Tao-of-Sailing/Sail-Pointer/releases/tag/v2.4.5)**），建议先核对校验和：
   ```zsh
   shasum -a 256 -c Sail-Pointer-2.4.5-macos-arm64-adhoc.zip.sha256
   ```
2. 解压后先退出旧版本（如有运行），再将 `随指而行.app` 拖入「应用程序」。
3. **首次打开（重要）：** 预发布安装包仅作本地 **ad-hoc** 签名，没有付费 Developer ID 正式签名，也未经过 Apple 公证。首次双击打开会遇到系统拦截提示：
   - 请点**取消**（不要关闭系统全局安全设置）。
   - 打开 **系统设置 → 隐私与安全性**，向下滚动找到被拦截的提示，点击 **仍要打开** 并按系统提示确认（参考 [Apple 官方说明](https://support.apple.com/zh-cn/102445)）。

### 2. 日常操作与快捷键

| 操作入口 | 说明 |
| --- | --- |
| **顶部菜单栏帆形图标** | 常驻顶部菜单栏（`LSUIElement`），可随时切换皮肤、开关焦点／波纹／修饰键特效、打开设置或皮肤工坊、退出应用。 |
| **程序坞（Dock）显隐** | 打开或最小化「设置」或「皮肤工坊」时显示 Dock 图标；全部窗口关闭后自动隐藏 Dock，桌面鼠标效果继续运行。 |
| **`⌘ W` 与 `⌘ Q`** | 窗口位于前台时，按 `Command + W` 关闭当前窗口；按 `Command + Q`（或菜单栏「退出随指而行」）完全退出进程。 |
| **`⌘ ⇧ ⌥ H` 全局热键** | 快速暂停或恢复全部效果；若该组合键被其他应用占用，可通过顶部菜单栏切换。 |
| **默认修饰键特效** | 按住 `Control`（荧光笔）、`Option`（激光笔）、`Command`（聚光灯）移动鼠标；可在设置内点击「配置按键…」重设 15 种组合或取消绑定。 |
| **中英双语切换** | 默认跟随 macOS 系统语言（`简体中文` / `English`），可在「关于 → 界面语言」随时切换。 |

**权限与迁移说明：**
- 应用监听全局鼠标事件并注册 Carbon 热键，代码不主动申请屏幕录制、输入监控或辅助功能权限；仅当系统在特定环境下主动提示时按需核对，无需预先打开全部隐私开关。
- 内部固定标识为 `io.github.tao-of-sailing.followpointer`；首次启动仅在新偏好域不存在时从旧测试域迁移偏好，绝不覆盖已有设置。自定义皮肤保存在 `~/Library/Application Support/随指而行/Skins`。

---

## 从源码构建与验证

零第三方依赖，仅需 Mac、Xcode Command Line Tools（`xcrun swiftc`、`sips`、`iconutil`、`codesign`）、系统 `zsh` 与 Python 3.9+：

```zsh
# 1. 便携源包与素材完整性自检（Windows 可用 py -3 scripts/verify.py 校验源包）
python3 scripts/verify.py

# 2. 编译 macOS App（相对路径、ad-hoc 签名、最低目标 macOS 13.0）
./scripts/build.sh

# 3. 运行逻辑、包资源与 AppKit 渲染全套测试
./scripts/test.sh

# 4. 生成本地测试 ZIP 与 SHA-256（可选）
./scripts/package.sh

# 5. 启动构建产物（若后台已有同 Bundle ID 实例运行，请先退出旧进程）
open dist/.build/随指而行.app
```

### 验证状态矩阵

完整历史基线、本轮实测与未验收项记录见 [docs/VALIDATION.md](docs/VALIDATION.md)。

| 目标环境 | 验证状态 | 说明与边界 |
| --- | --- | --- |
| **macOS 26.6（`arm64`，Swift 6.3.3）** | **本机实测通过（`v2.4.5`）** | 通过 `build.sh`、`test.sh`（`--logic` / `--resources` / `--desktop`）、UTF-8 ZIP 打包与 `ditto` 解包还原、`verify.py` 与 `audit_repo.py` |
| **macOS `x86_64`（Intel）** | **仅通过交叉编译与 CI 构建；未在 Intel 真机实测** | 本地 `ARCH=x86_64` 编译与资源检查通过，GitHub Actions `macos-15-intel` 通过 `--logic` 与 `--resources`，尚未在 Intel 硬件桌面验收 |
| **macOS 13.0–15.x / 多屏异 DPI / 全屏** | **仅构建目标（`LSMinimumSystemVersion = 13.0`）** | 实体键盘 `Cmd+W/Q` 与菜单栏点击在维护者 Apple Silicon 主力机有过 2.4.3/2.4.4 历史验证；旧系统尚无实机覆盖 |
| **网页交互复刻预览（`site/`）** | **已 Chrome CDP 与 Pages 实测** | 支持首图非阻塞加载、`Escape` 弹窗键盘路径与 `textContent` 安全渲染；仅限网页画布内交互 |
| **Windows / Linux** | **尚未支持** | Python `verify.py` 可检查源包完整度，无法构建或运行本 macOS 应用 |

---

## 开源协议、品牌边界与第三方声明

- **代码与内置角色／海浪素材（[LICENSE](LICENSE) · [NOTICE](NOTICE)）：** 采用 **Apache License 2.0**（`Copyright 2026 Tao-of-Sailing (航道 Tao.S)`），覆盖 Swift 源码、测试、脚本、网页交互预览、文档及四款内置角色与预览海浪图（`whale-design`、`captain-design`、`white-cat-concepts`、`hamster-design`、`preview-waves.png`）。
- **品牌素材政策（保留版权）：** 依据 Apache-2.0 第 6 条与 [NOTICE](NOTICE)，`航道 Tao.S` / `Tao.S` 名称、`L1` 双帆标志、`Z1` 小篆竖印、`signature*.png`、`app-icon-v2.png` 内嵌品牌签名与横幅保留版权。允许官方源码编译、评测/教程截图与官方安装包原样镜像；修改版对外发布请更换应用名称与图标，移除品牌签字落款。
- **素材溯源与第三方致谢：** 详见 [ASSET_PROVENANCE.md](ASSET_PROVENANCE.md)、[NOTICE.md](NOTICE.md) 与 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)（保留早期 Bibata `GPL-3.0` 与 Phinger `CC-BY-SA-4.0` 参考记录及横幅/篆印 `SIL OFL 1.1` 开源字体致谢）。

<details>
<summary><b>仓库结构一览</b></summary>

```text
Sail-Pointer/
├── Sources/                     # Swift/AppKit 源码（动作调度、修饰键、皮肤库、L10n、设置与工坊）
├── Tests/                       # 逻辑与皮肤库测试套件
├── assets/                      # 14 项运行 PNG、runtime-files.txt 与早期参考记录（不含 SVG）
├── docs/                        # 中英文使用文档、VALIDATION.md、界面截图与演示 GIF
├── scripts/                     # build.sh、test.sh、package.sh、verify.py、check-bundle.py、prepare-source.py
├── site/                        # 纯静态 GitHub Pages 网页交互复刻版
├── .github/workflows/           # macos.yml（双架构 CI）与 pages.yml（Pages 部署）
├── README.md / README.zh-CN.md  # 中英双语主页
├── LICENSE / NOTICE / NOTICE.md # Apache-2.0 协议与品牌标识版权声明
├── ASSET_PROVENANCE.md          # 逐项素材来源与授权边界
└── THIRD_PARTY_NOTICES.md       # 第三方参考许可与 SIL OFL 1.1 字体致谢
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
