# 第三方依赖与字体声明 / Third-Party Notices

本仓库原创代码、文档与内置角色/预览背景素材采用 **Apache License 2.0**（见 [LICENSE](LICENSE) 与 [NOTICE](NOTICE)，`Copyright 2026 Tao-of-Sailing (航道 Tao.S)`）。`Tao.S` 品牌标识与签名落款保留版权（见 [NOTICE.md](NOTICE.md)）。以下第三方组件、历史选型参考与开源字体分别适用各自原许可。

---

## 1. 运行时依赖边界

- macOS 原生应用没有第三方 Swift、Python 或 JavaScript 外部运行库依赖；`AppKit`、`Carbon`、`ImageIO`、`UniformTypeIdentifiers` 与 `Foundation` 来自 Apple 工具链与 macOS SDK。
- Python 构建辅助与自检脚本仅使用 Python 标准库。
- 应用界面与网页预览均不从外部 CDN 下载字体或遥测脚本，使用各自平台系统字体。

---

## 2. 早期光标主题参考（未编入应用）

两套开源光标主题仅用于早期本地指针形态参考。**原始 SVG 未进入本公开仓库，也未编入应用程序**。按原作者要求保留来源元数据、提交哈希与原许可证全文；本项目不覆盖或重新许可这两套上游项目。

| 项目与作者 | 固定版本（Commit） | 上游许可 | 包内原文 |
| --- | --- | --- | --- |
| Bibata_Cursor（ful1e5 与贡献者） | `ddb09273cde49faeb6a32282660ff4293f52d6e0` | GPL-3.0 | [bibata/LICENSE](assets/theme-references/bibata/LICENSE) |
| phinger-cursors（phisch） | `d8196cd133e5c168adbc84838da673ca0b8593b5` | CC-BY-SA-4.0 | [phinger/LICENSE](assets/theme-references/phinger/LICENSE) |

- [原作者署名声明](assets/theme-references/ATTRIBUTION.md)（其中作者姓名为第三方项目上游署名，非本项目持有者身份信息）。
- 上游仓库地址记录在 [Bibata 元数据](assets/theme-references/bibata/source.json) 与 [Phinger 元数据](assets/theme-references/phinger/source.json)，SHA-256 逐字节核验见 [docs/VALIDATION.md](docs/VALIDATION.md)。

---

## 3. 文档横幅与品牌落款开源字体（SIL OFL 1.1）

README 顶部亮/暗横幅与底部统一品牌落款（托管于 `Tao-of-Sailing/Tao-of-Sailing`）渲染并引用以下开源字体（均遵循 **SIL Open Font License 1.1**）：

- **Kaiyuan Small Seal Font（开元小篆）**
  - 上游仓库：[frankslin/kaiyuan-small-seal-font](https://github.com/frankslin/kaiyuan-small-seal-font)
  - 许可：**SIL Open Font License 1.1 (OFL-1.1)**
  - 公版底本：清同治十二年陈昌治刻本《说文解字》（1873）
  - 使用字形：`U+3E897`（𣃚，「航」之本字）、`U+3D55D`（道），静态矢量化嵌入统一页脚与横幅篆印中。
- **静态横幅渲染字体：**
  - **LXGW WenKai（霞鹜文楷）**：[lxgw/LxgwWenKai](https://github.com/lxgw/LxgwWenKai)（SIL OFL 1.1）
  - **Source Sans 3**：[adobe-fonts/source-sans](https://github.com/adobe-fonts/source-sans)（SIL OFL 1.1）
  - **Noto Sans SC**：[notofonts/noto-cjk](https://github.com/notofonts/noto-cjk)（SIL OFL 1.1）
  - **Source Code Pro**：[adobe-fonts/source-code-pro](https://github.com/adobe-fonts/source-code-pro)（SIL OFL 1.1）

---

## 4. 开发、构建与部署工作流引用

`.github/workflows/macos.yml` 与 `.github/workflows/pages.yml` 引用的 GitHub Actions（如 `actions/checkout`、`actions/upload-artifact`、`actions/configure-pages`、`actions/upload-pages-artifact`、`actions/deploy-pages`）属于 GitHub CI/CD 工作流引用，不随应用程序或离线安装包分发。
