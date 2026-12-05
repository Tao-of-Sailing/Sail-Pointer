# 验证基线 / Validation Baseline

本文件严格区分历史验收、`v2.4.5 (25)` 本地与 clean-room 实测、线上 CI/Pages/Release 实测以及尚未验证事项。日期：2026-12-05，当前版本：`2.4.5 (25)`。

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
| 源包与资产自检 | `python3 scripts/verify.py` | **通过（85 源文件）** | 必选文档、SHA-256 清单、相对链接、隐私标记、PNG CRC、去元数据、透明单图示例与 `site/` 资源均合法；全库去敏零命中旧测试路径名称 |
| 公开仓库预推审计 | `audit_repo.py .` | **通过（0 warnings, 0 errors）** | 无 BOM、无坏链、无本机路径泄露、无超大文件 |
| 隐私与去 AI 腔扫描 | `grep -rnE ...` | **零命中** | 无本机用户主目录绝对路径、个人邮箱、禁用句式或 Emoji 标题 |
| `arm64` 原生构建 | `./scripts/build.sh` | **通过** | 编译 `v2.4.5 (25)` 原生双语 App（改用 `assets/whale-design/`）、生成 `AppIcon.icns` 与 `SkinTemplate.zip`、完成 ad-hoc 签名 |
| 全套逻辑与 AppKit 测试 | `./scripts/test.sh` | **通过** | `--logic`（四款角色动画/待机/中断 + 15 种修饰键）、`--resources`（`BUNDLE PASS`）、`--desktop`（皮肤库、偏好迁移、DIY 不选中、中英设置面板原生渲染） |
| `x86_64` 交叉构建与资源检查 | `ARCH=x86_64 ./scripts/build.sh` + `./scripts/test.sh --resources` | **通过** | 源码可交叉编译 Intel 二进制且资源/minOS/签名合法；**不证明 Intel 真机交互兼容** |
| UTF-8 ZIP 打包与解包还原 | `./scripts/package.sh` + Python `zipfile` + `ditto -x -k` | **通过（42 条目，26 条非 ASCII 均含 `0x800`）** | 生成 `Sail-Pointer-2.4.5-macos-arm64-adhoc.zip` 与 `.sha256`；验证 Python 读取无乱码、`ditto` 解包保持可执行位且 `codesign --verify --deep --strict` 通过 |
| 临时目录 Clean-Room 构建 | `scripts/prepare-source.py` + `ditto` 解包至 `/tmp` 后完整 `verify`/`build`/`test`/`package` | **通过（`CLEAN_ROOM_UTF8_PASS`）** | 脱离工作目录可独立零外部依赖完成校验、编译、测试与 UTF-8 打包 |
| 演示动图与帧图人工核验 | AppKit 离屏渲染 + `ffmpeg` 编码 + 抽帧视觉检查 | **通过（设置 EN 0.21 MB / ZH 223 KB；幻灯片演练 EN 737 KB / ZH 758 KB）** | `demo-sail-pointer*.gif`（`n=0/27/54`）与 `demo-desktop-{en,zh}.gif`（`n=26/54/78/96/114`）均逐帧检查。注：自动化 CLI 会话无 macOS 屏幕录制 TCC 权限（`CGPreflightScreenCaptureAccess() == false`），故 `demo-desktop-*.gif` 为使用 `Sail-Pointer` 原生绘制引擎在模拟讨论会文档上的程序叠加演练，非实机跨应用 `screencapture` 录屏 |
| 网页交互复刻预览 (`site/`) | Chrome DevTools Protocol（`1280×960` 与 `390×900`） | **通过（0 水平溢出）** | 实测首图未完前 120ms 内语言按钮可交互、`Escape` 关闭工坊弹窗且焦点回位、假 PNG 提示报错、含 `<img src=x>` 文件名只以纯文本渲染（`childElementCount == 0`）、`v2.4.5` 双芯片直链与 OG Meta 完整；仅限网页画布内模拟 |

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

- **GitHub Actions 与 Pages 已实测通过：**
  - `Deploy Interactive Preview to GitHub Pages`（Run [`47508338754`](https://github.com/Tao-of-Sailing/Sail-Pointer/actions/runs/47508338754)）：`deploy` 作业在 14s 内 `success`，站点上线于 `https://tao-of-sailing.github.io/Sail-Pointer/`。
  - `macOS build`（Run [`47509997416`](https://github.com/Tao-of-Sailing/Sail-Pointer/actions/runs/47509997416) 提交 `77a7009` 与 Run [`47511544495`](https://github.com/Tao-of-Sailing/Sail-Pointer/actions/runs/47511544495) 提交 `a35a6d0`）：`build (macos-15, arm64)` 与 `build (macos-15-intel, x86_64)` 均完成 `Build`、`Logic tests`、`Resource checks`、`Package local ad-hoc artifact` 与 `upload-artifact` 并全部 `success`。
- **线上资产与 Release `v2.4.4` 下载核验通过：**
  - 通过 `curl -sI` 实测返回 `HTTP 200`：Pages 页面与全部 14 项 `site/assets/*.png`、`styles.css`（含 `.ws-thumb-box canvas` 修复）、`app.js`；主页仓库 `banner-sail-pointer-{light,dark}.png` 与页脚 SVG；本仓库 `docs/demo-sail-pointer.gif` 与 4 张 `docs/screenshots/*.png`（中文版 `docs/demo-sail-pointer-zh.gif` 与 `README.zh-CN.md` 链接随后同步上线）。
  - 预发布版 [`v2.4.4`](https://github.com/Tao-of-Sailing/Sail-Pointer/releases/tag/v2.4.4)（`isPrerelease: true`）全部 4 个附件返回 `HTTP 200`，经 `gh release download v2.4.4` 回读并用 `shasum -a 256 -c` 校验通过：
    - `Sail-Pointer-2.4.4-macos-arm64-adhoc.zip`（15,688,351 B）：`c4d4ccfbda5846402f554c965990a4a2cdd73495f59315826432615fdc7d93ae`
    - `Sail-Pointer-2.4.4-macos-x86_64-adhoc.zip`（15,721,013 B）：`24685f8a8c4b6f67c78d16b0d15364559947fabcf0d186eb6b0e3ac12438a7f5`
- **尚未覆盖范围：**
  - GitHub 网页与 Pages 在交互式浏览器子代理中曾部分巡检后被用户手动取消（未产生最终 `BROWSER_HOST_FACTS` 签收）；已由本地 Chrome CDP + 线上 `curl -sI` / Deployed CSS 匹配补核，登录态 GitHub Dark 模式全页面交互仍以线上最终浏览器查看为准；
  - 本轮未替换本机已运行的 `/Applications/随指而行.app`，故未对新打包双语二进制执行实体菜单栏点击与前台 `Cmd+W/Q`（见第 4 节说明）；
  - Intel (`x86_64`) Mac 真机桌面运行与交互（CI 仅代表云端交叉构建与逻辑/资源测试）；
  - macOS `13.0` 至 `15.x` 旧系统实机运行；
  - 多屏混合 DPI、投影仪与全屏应用边界下的实机表现；
  - 下载后的 Gatekeeper 隔离属性实际弹框与「仍要打开」实操体验；
  - Developer ID 正式签名与 Apple 公证（当前全线为 `ad-hoc` 本地签名）；
  - Windows / Linux 客户端实现（暂无实现）。
