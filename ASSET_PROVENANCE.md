# 素材来源与授权边界 / Asset Provenance & Licensing

本文件记录全部图片素材的制作方式、用途与授权边界。**本项目的源码与内置角色/波形素材遵循 Apache License 2.0；`Tao.S` / `航道 Tao.S` 品牌标识与署名落款保留全部版权（All Rights Reserved）**，详见 [LICENSE](LICENSE)、[NOTICE](NOTICE) 与 [NOTICE.md](NOTICE.md)。

| 文件 | 来源与制作方式 | 用途 | 授权状态 |
| --- | --- | --- | --- |
| [assets/whale-design/whale-atlas-v1.png](assets/whale-design/whale-atlas-v1.png) | 作者提供的原创参考并经 AI 辅助生成与定稿 | 肥鱼鲸鲸运行图集 | **Apache-2.0**（随本项目开源） |
| [assets/captain-design/海风木艇.png](assets/captain-design/海风木艇.png) | 作者提供并确认的船长默认形象 | 船长阿渡默认图 | **Apache-2.0**（随本项目开源） |
| [assets/captain-design/船长动作.png](assets/captain-design/船长动作.png) | 延续选定船长造型的 AI 辅助动作图集 | 船长阿渡交互图集 | **Apache-2.0**（随本项目开源） |
| [assets/captain-design/港湾待机.png](assets/captain-design/港湾待机.png) | 延续选定船长造型的 AI 辅助待机图集 | 船长阿渡待机图集 | **Apache-2.0**（随本项目开源） |
| [assets/white-cat-concepts/基础交互.png](assets/white-cat-concepts/基础交互.png) | 作者提供简笔草图并由 AI 辅助生成 | 小白喵喵交互图集 | **Apache-2.0**（随本项目开源） |
| [assets/white-cat-concepts/待机一.png](assets/white-cat-concepts/待机一.png) | 延续选定白猫造型的 AI 辅助待机图集 | 小白喵喵待机图集一 | **Apache-2.0**（随本项目开源） |
| [assets/white-cat-concepts/待机二.png](assets/white-cat-concepts/待机二.png) | 延续选定白猫造型的 AI 辅助待机图集 | 小白喵喵待机图集二 | **Apache-2.0**（随本项目开源） |
| [assets/white-cat-concepts/透明单图示例.png](assets/white-cat-concepts/透明单图示例.png) | 从白猫透明图集程序导出默认姿势 | DIY 单图模板示例 | **Apache-2.0**（随本项目开源） |
| [assets/hamster-design/基础交互.png](assets/hamster-design/基础交互.png) | 依据作者选定参考由 AI 辅助生成 | 鼠鼠布丁交互图集 | **Apache-2.0**（随本项目开源） |
| [assets/hamster-design/待机一.png](assets/hamster-design/待机一.png) | 延续奶油仓鼠造型的 AI 辅助待机图集 | 鼠鼠布丁待机图集一 | **Apache-2.0**（随本项目开源） |
| [assets/hamster-design/待机二.png](assets/hamster-design/待机二.png) | 延续奶油仓鼠造型的 AI 辅助待机图集 | 鼠鼠布丁待机图集二 | **Apache-2.0**（随本项目开源） |
| [assets/follow-pointer-design/preview-waves.png](assets/follow-pointer-design/preview-waves.png) | 依据界面配色生成的海浪预览底纹 | 预览区背景底纹 | **Apache-2.0**（随本项目开源） |
| [assets/app-icon/app-icon-v2.png](assets/app-icon/app-icon-v2.png) | 作者提供的帆形指针设计（内含 `Tao.S` + `Z1` 篆印） | App 图标母版 | **品牌标识保留版权**（仅限本应用原样分发使用，不含商标与二次改标授权） |
| [assets/follow-pointer-design/signature.png](assets/follow-pointer-design/signature.png) | 作者品牌 `Tao.S` + `Z1` 浅底签字落款 | 设置侧栏浅色落款 | **品牌标识保留版权（All Rights Reserved）** |
| [assets/follow-pointer-design/signature-dark.png](assets/follow-pointer-design/signature-dark.png) | 作者品牌 `Tao.S` + `Z1` 深底签字落款 | 设置侧栏深色落款 | **品牌标识保留版权（All Rights Reserved）** |
| `docs/screenshots/*.png` 与 `docs/demo-*.gif` | 本项目 v2.4.4 / v2.4.5 原生 AppKit 截取与中英文演示动画 | 文档演示与截图 | 文档界面展示随本项目；其中品牌图标与签字元素保留版权 |

## 程序生成与脱敏边界

- 运行 PNG 输入清单见 [assets/runtime-files.txt](assets/runtime-files.txt)（共 14 项）。构建脚本生成的 `AppIcon.icns`、`SkinTemplate.zip` 继承上述对应条目的许可状态。
- 菜单栏帆形图标由 `Sources/SettingsPanel.swift` 代码绘制；早期 Bibata、Phinger 参考 SVG 未随包提供（记录见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)）。
- 所有仓库内 PNG 均已剥离 EXIF、PNG 文本块与内容凭证元数据（保留 IHDR/IDAT 与显示数据）。原始参考草图、私有测试截图、用户自定义皮肤库与过程文档不进入公开仓库。
