# 验证基线 / Validation Baseline

本文件严格区分历史验收、本次公开化打磨本地实测、线上部署实测（待上线后补齐）以及尚未验证事项。日期：2026-12-05，版本：`2.4.4 (24)`。

---

## 1. 本机环境

- **硬件与系统：** Apple Silicon (`arm64`)，macOS 26.6 (`25G72`)
- **工具链：** Apple Swift `6.3.3`，Python `3.13.17`，系统 `zsh`、`sips`、`iconutil`、`codesign`、`xcrun`、`ffmpeg`、Google Chrome Headless
- **显式最低部署目标：** `macOS 13.0`（构建目标不等于旧系统实机验收）
- **依赖边界：** 零第三方 Swift / Python / JavaScript 运行时依赖

---

## 2. 本地打磨与构建实测（推送前）

所有打包和自检均在独立公开仓库副本与临时干净目录内运行，原研发工程及本机 `/Applications/随指而行.app` 均未改动。

| 检查项 | 命令 / 工具 | 结果 | 证明边界 |
| --- | --- | --- | --- |
| 源包与资产自检 | `python3 scripts/verify.py` | **通过（82 源文件）** | 必选文档、SHA-256 清单、相对链接、隐私标记、PNG CRC、去元数据、透明单图示例与 `site/` 资源均合法 |
| 公开仓库预推审计 | `audit_repo.py .` | **通过（0 warnings, 0 errors）** | 无 BOM、无坏链、无本机路径泄露、无超大文件 |
| 隐私与去 AI 腔扫描 | `grep -rnE ...` | **零命中** | 无本机用户主目录绝对路径、个人邮箱、禁用句式或 Emoji 标题 |
| `arm64` 原生构建 | `./scripts/build.sh` | **通过** | 编译含 `L10n.swift` 的原生双语 App、生成 `AppIcon.icns` 与 `SkinTemplate.zip`、完成 ad-hoc 签名 |
| 全套逻辑与 AppKit 测试 | `./scripts/test.sh` | **通过** | `--logic`（四款角色动画/待机/中断 + 15 种修饰键）、`--resources`（`BUNDLE PASS`）、`--desktop`（皮肤库、偏好迁移、DIY 不选中、中英设置面板原生渲染） |
| `x86_64` 交叉构建与资源检查 | `ARCH=x86_64 ./scripts/build.sh` + `./scripts/test.sh --resources` | **通过** | 源码可交叉编译 Intel 二进制且资源/minOS/签名合法；**不证明 Intel 真机交互兼容** |
| 本地压缩包与校验和生成 | `./scripts/package.sh` | **通过** | 生成 `随指而行-2.4.4-macos-arm64-adhoc.zip` 与 `.sha256`（含 `LICENSE`、`NOTICE`、`NOTICE.md`、`安装说明.md` 等） |
| 临时目录 Clean-Room 构建 | `scripts/prepare-source.py` 解包至 `/tmp` 后执行 `verify.py` / `build.sh` / `test.sh` | **通过** | 脱离工作目录可独立零外部依赖完成校验、编译与测试 |
| 2.4.4 截图与 5 秒演示 GIF | AppKit 离屏渲染 + `ffmpeg` 编码 + 帧图人工核验 | **通过（GIF 0.21 MB）** | 核验了提取帧（`n=0/27/54`）及全部 4 张 2.4.4 PNG 截图，无裁切遮挡 |
| 网页交互复刻预览 (`site/`) | Chrome Headless HTTP 服务（`1280×1040`、`500×900` 窄屏、Dark 中文与 `scrollWidth` 探测） | **通过（0 水平溢出）** | 纯静态零外网请求；仅限网页画布内交互模拟 |

---

## 3. 第三方许可原文核验

| 原文 | 上游固定提交 | SHA-256 |
| --- | --- | --- |
| [Bibata LICENSE](../assets/theme-references/bibata/LICENSE) | `ddb09273cde49faeb6a32282660ff4293f52d6e0` | `fe92c7ac268ce17193b98298336d3793a843a94eba9efc7ad112f9f48ad9b214` |
| [Phinger LICENSE](../assets/theme-references/phinger/LICENSE) | `d8196cd133e5c168adbc84838da673ca0b8593b5` | `87a816969906840bf7af8d4d01cdfad4741b18946365e1f286007935509f2edb` |

横幅与落款引用字体的 `SIL OFL 1.1` 致谢见 [THIRD_PARTY_NOTICES.md](../THIRD_PARTY_NOTICES.md)。

---

## 4. 历史桌面基线（非本轮新测）

- 维护者主力 Apple Silicon Mac 上此前验证过 2.4.4 多次启动、8 态设置/工坊生命周期、Dock 显隐与顶部菜单栏帆形图标实景显示（固定标识 `io.github.tao-of-sailing.followpointer` 解决旧标识被 ControlCenter 标记为 `blocked` 的问题），以及 2.4.3 实体键盘前台 `Command + W` / `Command + Q` 交互。
- 注意：本轮因本机后台已有同 Bundle ID 实例运行，未强行替换或关闭现有安装版执行新轮实体菜单点击与 `Command + W/Q`；不将 `--self-test` 或 `visible=true` 等同于实体菜单点击验收。

---

## 5. 线上部署验收与尚未验证边界

- **待上线后补测并更新：** GitHub 仓库双模式页面渲染、Raw 横幅/页脚图标加载、GitHub Actions（`macos-15` arm64 与 `macos-15-intel` x86_64）云端通过、GitHub Pages（`site/`）实景访问、以及 `v2.4.4` Release 下载校验和。
- **尚未覆盖范围：**
  - Intel (`x86_64`) Mac 真机运行与交互；
  - macOS `13.0` 至 `15.x` 旧系统实机运行；
  - 多屏混合 DPI、投影仪与全屏应用边界下的实机表现；
  - 下载后的 Gatekeeper 隔离属性实际弹框与「仍要打开」实操体验；
  - Developer ID 正式签名与 Apple 公证（当前全线为 `ad-hoc` 本地签名）；
  - Windows / Linux 客户端实现（暂无实现）。
