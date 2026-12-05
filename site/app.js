(() => {
  "use strict";

  const PALETTES = [
    { zh: "琥珀", en: "Amber", css: "rgba(255, 166, 13, 1)", hex: "#ffa60d" },
    { zh: "青绿", en: "Teal", css: "rgba(5, 176, 166, 1)", hex: "#05b0a6" },
    { zh: "洋红", en: "Magenta", css: "rgba(232, 51, 133, 1)", hex: "#e83385" },
  ];

  const CHORD_CHOICES = [0, 1, 2, 4, 8, 3, 5, 9, 6, 10, 12, 7, 11, 13, 14, 15];
  const CHORD_SYMBOLS = ["^", "⌥", "⌘", "⇧"];

  const I18N = {
    en: {
      topTitle: "Sail-Pointer · 随指而行",
      scopeBadge: "Browser Interactive Replica",
      scopeNote: "Make your cursor easy to follow—with a companion of your own. Canvas preview only; cross-app click-through overlays, menu bar icon, and global hotkeys run in the native macOS app.",
      lightLabel: "Light",
      darkLabel: "Dark",
      downloadBtn: "Download v2.4.5 ↓",
      appName: "Sail-Pointer",
      navAppearance: "Appearance",
      navAbout: "About",
      headingEffects: "Appearance & Effects",
      pauseEffects: "Pause Effects",
      resumeEffects: "Resume Effects",
      skinSection: "Companion Skin",
      moreSkins: "More Skins ⌄",
      collapseSkins: "Collapse ⌃",
      livePreview: "Live Preview",
      simMove: "Sweep Move",
      simClick: "Left Click",
      simRightClick: "Right Click",
      simScrollUp: "Scroll Up",
      simScrollDown: "Scroll Down",
      simIdle: "Random Idle",
      naturalScroll: "Natural Scroll",
      pointerFocus: "Pointer Focus",
      clickRipples: "Click Ripples",
      modifierEffects: "Modifier Effects",
      configureKeys: "Configure…",
      hideKeys: "Hide Keys ⌃",
      effectHighlighter: "Highlighter",
      effectLaser: "Laser",
      effectSpotlight: "Spotlight",
      bindingHint: "Hold the configured key(s) while moving the pointer inside the preview (or use simulated modifier chips above). Occupied chords cannot be duplicated.",
      highlightColor: "Highlight Color",
      haloDiameter: "Halo Diameter",
      fillOpacity: "Fill Opacity",
      openWorkshopBtn: "Skin Workshop…",
      footerHint: "In the native macOS app, effects continue running after closing this window.",
      aboutHeading: "Sail-Pointer · 随指而行",
      aboutVer: "Version 2.4.5 (Build 25) · macOS 13.0 build target · Native Swift / AppKit",
      aboutMotto: "Tao.S (航道) · Light on the helm, moving with the wind.",
      languageLabel: "Language / 界面语言",
      whyTitle: "Origin",
      whyText: "Built over a lunch break with an LLM before an afternoon seminar when I needed a pointer laser on Mac and saw the common options in my search were paid. Later refined into a native AppKit companion with four animated characters, 15 modifier-key combinations, and a DIY skin workshop.",
      licenseTitle: "License & Asset Boundaries",
      licenseText: "Source code, scripts, web preview, and built-in character/wave assets are licensed under Apache-2.0 (Copyright 2026 Tao-of-Sailing). Tao.S brand names, twin-sail mark, seals, and signatures retain All Rights Reserved copyright (official source builds and review screenshots permitted; modified forks should replace brand marks). Ad-hoc signed pre-releases require Gatekeeper \"Open Anyway\".",
      repoLink: "Repository ↗",
      releasesLink: "Releases ↗",
      issuesLink: "Issues ↗",
      gatekeeperTitle: "First Launch on macOS (Ad-hoc Signed Build)",
      gatekeeperDesc: 'Pre-built Release ZIPs are ad-hoc signed without a paid Developer ID certificate or Apple notarization. After moving <code>随指而行.app</code> to Applications, if Gatekeeper blocks the first launch, click Cancel, open <strong>System Settings → Privacy &amp; Security → Open Anyway</strong> (Apple Support KB 102445), or build directly from source with <code>./scripts/build.sh</code>.',
      controlsTitle: "Real Desktop Controls",
      controlsDesc: 'Click the sail icon in the top macOS menu bar to switch skins, pause/resume (<code>⌘⇧⌥H</code>), or quit. Opening Settings or Workshop shows the Dock icon; closing all windows hides the Dock icon while desktop overlays keep running. Press <code>⌘W</code> to close the front window or <code>⌘Q</code> to quit.',
      wsWinTitle: "Skin Workshop · DIY",
      wsHeading: "Let your own character sail with the pointer.",
      wsSub: "Import a transparent PNG (32–2048 px, max 10 MB) to test it in this canvas. Preview only for the current browser session — cleared on refresh, nothing is uploaded.",
      wsImportPng: "Import Single PNG…",
      wsGuideLink: "12-Pose Template Guide ↗",
      wsColSkin: "Skin",
      wsColType: "Type",
      wsColHome: "Home",
      wsUse: "Use",
      wsPin: "Pin to Home Slot…",
      wsPinned: "Pinned",
      wsDelete: "Delete",
      wsNote: "Home keeps 2 pinned slots alongside None. Imported PNGs run only until page refresh; for persistent local storage and 12-pose sprite sheets, use the native macOS app.",
      dlTitle: "Download Sail-Pointer v2.4.5 for macOS",
      dlSub: "Not sure which Mac chip you have? Click the Apple icon () → About This Mac: M1/M2/M3/M4+ is Apple Silicon; Core i5/i7/i9 is Intel. Build target: macOS 13.0+ (see Validation Baseline for tested systems).",
      dlReleasePage: "Release Notes & .sha256 ↗",
      dlArmBadge: "Recommended · Verified on M-series Mac",
      dlArmName: "Apple Silicon (M1 / M2 / M3 / M4+)",
      dlIntelBadge: "Experimental · CI cross-build (untested on Intel Mac)",
      dlIntelName: "Intel Mac (x86_64)",
      loadingThumb: "Loading…",
      errNotPng: "Only valid PNG files (.png with PNG header) are supported.",
      errTooLarge: "PNG file exceeds 10 MB limit.",
      errBadDimensions: "PNG dimensions must be between 32×32 and 2048×2048 px.",
      errDecodeFailed: "Could not decode this PNG image. Please choose another file.",
      none: "None",
      captain: "Captain A'du",
      whale: "Chubby Whale",
      whiteCat: "Snowball Cat",
      hamster: "Pudding Hamster",
      diyCustom: "DIY Custom",
      unbound: "Unbound",
      chordSuffix: "Chord",
      allUnbound: "All effects unbound",
      activePrefix: "Active: ",
      builtinType: "Built-in",
      singleType: "Single PNG",
      slotPrefix: "Slot ",
      idlePaused: "Paused",
      statusHint: "Move, click, or scroll inside canvas",
    },
    zh: {
      topTitle: "随指而行 · Sail-Pointer",
      scopeBadge: "浏览器交互复刻预览",
      scopeNote: "让演示更清楚，让鼠标有个自己的小伙伴。本页仅限网页画布内交互试玩；跨应用穿透浮层、顶部菜单栏与全局热键仅在 macOS 原生客户端运行。",
      lightLabel: "浅色",
      darkLabel: "深色",
      downloadBtn: "下载 v2.4.5 ↓",
      appName: "随指而行",
      navAppearance: "外观与效果",
      navAbout: "关于",
      headingEffects: "外观与效果",
      pauseEffects: "暂停效果",
      resumeEffects: "恢复效果",
      skinSection: "皮肤",
      moreSkins: "更多皮肤 ⌄",
      collapseSkins: "收起皮肤 ⌃",
      livePreview: "效果预览",
      simMove: "移动转身",
      simClick: "左键点击",
      simRightClick: "右键波纹",
      simScrollUp: "向上滚动",
      simScrollDown: "向下滚动",
      simIdle: "随机待机",
      naturalScroll: "自然滚动",
      pointerFocus: "指针聚焦",
      clickRipples: "点击波纹",
      modifierEffects: "修饰键特效",
      configureKeys: "配置按键…",
      hideKeys: "收起配置 ⌃",
      effectHighlighter: "荧光笔",
      effectLaser: "激光笔",
      effectSpotlight: "聚光灯",
      bindingHint: "按住按键在预览区移动鼠标（或点击上方模拟修饰键）。组合键需同时按下；已占用的组合不可重复选择。",
      highlightColor: "高亮配色",
      haloDiameter: "光圈直径",
      fillOpacity: "填充强度",
      openWorkshopBtn: "皮肤工坊…",
      footerHint: "在原生 macOS 应用中，关闭窗口后效果继续运行。",
      aboutHeading: "随指而行 · Sail-Pointer",
      aboutVer: "版本 2.4.5（Build 25）· macOS 13.0 构建目标 · 原生 Swift / AppKit",
      aboutMotto: "航道 Tao.S · 顺风轻舵，自然而为。",
      languageLabel: "界面语言 / Language",
      whyTitle: "缘起",
      whyText: "为了下午讨论会上展示文档需要用到鼠标激光笔，中午搜了一圈常见榜单上的工具大都要收费，灵机一动借助大模型做出了第一版；随后打磨成包含四款内置角色、15 种修饰键组合与 DIY 皮肤工坊的原生 AppKit 伙伴。",
      licenseTitle: "许可与素材边界",
      licenseText: "源代码、脚本、网页交互预览及四款内置角色／预览海浪素材采用 Apache-2.0 协议（Copyright 2026 Tao-of-Sailing）；Tao.S 品牌名称、双帆标志、小篆印章与签字落款保留全部版权（允许官方源码编译与评测截图展示，修改版对外发布需移除并替换品牌标识）。预发布归档使用 ad-hoc 签名，首次打开请按 Gatekeeper「仍要打开」操作。",
      repoLink: "项目仓库 ↗",
      releasesLink: "发布版本 ↗",
      issuesLink: "问题反馈 ↗",
      gatekeeperTitle: "首次打开说明（ad-hoc 本地签名）",
      gatekeeperDesc: '预发布压缩包仅做 ad-hoc 本地签名，未购买 Developer ID 或进行 Apple 公证。将 <code>随指而行.app</code> 拖入「应用程序」后若遇拦截，请点击取消，前往<strong>系统设置 → 隐私与安全性 → 仍要打开</strong>（参考 Apple 官方说明 KB 102445），或通过 <code>./scripts/build.sh</code> 源码本地构建。',
      controlsTitle: "桌面实际操控",
      controlsDesc: '点击顶部菜单栏帆形图标可切换皮肤、暂停／恢复（<code>⌘⇧⌥H</code>）或退出。打开设置或工坊时程序坞显示图标；全部关闭后隐藏程序坞，桌面效果继续运行。前台按 <code>⌘W</code> 关闭当前窗口，<code>⌘Q</code> 退出进程。',
      wsWinTitle: "皮肤工坊 · DIY",
      wsHeading: "让自己的角色，随指而行。",
      wsSub: "可选择透明 PNG 图片（32–2048 px，不超过 10 MB）直接在画布实时试跑。仅在当前网页会话预览，刷新后清除，不会上传文件。",
      wsImportPng: "导入单张 PNG…",
      wsGuideLink: "12 姿势模板说明 ↗",
      wsColSkin: "皮肤",
      wsColType: "类型",
      wsColHome: "首页",
      wsUse: "使用",
      wsPin: "固定到首页…",
      wsPinned: "已固定",
      wsDelete: "删除",
      wsNote: "首页保留两个常驻位置。网页导入的 PNG 仅本次会话有效，刷新清除；如需本地永久保存或 12 姿势图集，请使用原生 macOS 客户端。",
      dlTitle: "下载 Sail-Pointer v2.4.5（macOS 版）",
      dlSub: "不确定自己的 Mac 芯片型号？点击屏幕左上角苹果图标（）→「关于本机」：M1/M2/M3/M4+ 选 Apple 芯片版；Core i5/i7/i9 选 Intel 版。最低构建目标为 macOS 13.0（实测系统范围见验证基线）。",
      dlReleasePage: "版本说明与 .sha256 ↗",
      dlArmBadge: "推荐 · 已在 M 系列 Mac 本机与 CI 验证",
      dlArmName: "Apple 芯片（M1 / M2 / M3 / M4+）",
      dlIntelBadge: "实验交叉构建 · 尚未在 Intel 真机实测",
      dlIntelName: "Intel 芯片（x86_64）",
      loadingThumb: "加载中…",
      errNotPng: "仅支持有效 PNG 图片（需包含 .png 后缀与 PNG 文件头）。",
      errTooLarge: "图片体积超过 10 MB 限制，请压缩后再试。",
      errBadDimensions: "PNG 尺寸须在 32×32 至 2048×2048 像素之间。",
      errDecodeFailed: "无法解码该 PNG 图片，请检查文件是否完整。",
      none: "无皮肤",
      captain: "船长阿渡",
      whale: "肥鱼鲸鲸",
      whiteCat: "小白喵喵",
      hamster: "鼠鼠布丁",
      diyCustom: "DIY 自定义",
      unbound: "未绑定",
      chordSuffix: "组合键",
      allUnbound: "所有特效均未绑定",
      activePrefix: "当前：",
      builtinType: "内置",
      singleType: "单张 PNG",
      slotPrefix: "常驻 ",
      idlePaused: "已暂停",
      statusHint: "在画布内移动、点击或滚动滚轮体验",
    },
  };

  const state = {
    lang: "en",
    theme: "light",
    page: "effects",
    enabled: true,
    selectedSkin: "builtin:2",
    pinned: ["builtin:2", "builtin:1"],
    expanded: false,
    focus: true,
    ripples: true,
    modifierEffects: true,
    bindings: [1, 2, 4],
    palette: 0,
    diameter: 72,
    opacity: 0.18,
    naturalScroll: true,
    realMods: 0,
    simMods: 0,
    customSkins: [],
    wsSelected: "builtin:2",
    images: {},
    failedAssets: new Set(),
    lastFocusedBeforeModal: null,
  };

  const PRIORITY_ASSETS = [
    "captain-helm.png", "whale-atlas-v1.png", "captain-poses.png", "captain-harbor.png",
  ];
  const SECONDARY_ASSETS = [
    "white-cat-basic.png", "white-cat-idle-1.png", "white-cat-idle-2.png",
    "hamster-basic.png", "hamster-idle-1.png", "hamster-idle-2.png",
  ];

  function refreshLoadedVisuals() {
    document.querySelectorAll(".skin-card canvas").forEach(canvas => {
      if (canvas.dataset.skinRef) renderSkinCardThumb(canvas, canvas.dataset.skinRef);
    });
    if (!document.getElementById("workshopModal").hidden) {
      const wsCanvas = document.getElementById("wsThumbCanvas");
      if (wsCanvas) renderSkinCardThumb(wsCanvas, state.wsSelected);
    }
  }

  function loadAssetGroup(names) {
    return Promise.all(names.map(name => new Promise(resolve => {
      const img = new Image();
      img.onload = () => {
        state.images[name] = img;
        state.failedAssets.delete(name);
        refreshLoadedVisuals();
        resolve();
      };
      img.onerror = () => {
        state.failedAssets.add(name);
        refreshLoadedVisuals();
        resolve();
      };
      img.src = `./assets/${name}`;
    })));
  }

  function startAssetLoading() {
    loadAssetGroup(PRIORITY_ASSETS).then(() => loadAssetGroup(SECONDARY_ASSETS));
  }

  function t(key) { return I18N[state.lang][key] || I18N.en[key] || key; }

  function skinTitle(ref) {
    if (ref === "builtin:0") return t("none");
    if (ref === "builtin:2") return t("captain");
    if (ref === "builtin:1") return t("whale");
    if (ref === "builtin:3") return t("whiteCat");
    if (ref === "builtin:5") return t("hamster");
    if (ref === "action:diy") return t("diyCustom");
    const custom = state.customSkins.find(s => s.ref === ref);
    return custom ? custom.name : ref;
  }

  function chordTitle(mask) {
    if (mask === 0) return t("unbound");
    const sym = CHORD_SYMBOLS.filter((_, i) => (mask & (1 << i)) !== 0).join("");
    const singles = { 1: "Control", 2: "Option", 4: "Command", 8: "Shift" };
    return singles[mask] ? `${sym} ${singles[mask]}` : `${sym} ${t("chordSuffix")}`;
  }

  function bindingsSummary() {
    const names = [t("effectHighlighter"), t("effectLaser"), t("effectSpotlight")];
    const parts = state.bindings
      .map((k, i) => k ? `${chordTitle(k).split(" ")[0]} ${names[i]}` : null)
      .filter(Boolean);
    return parts.length ? parts.join(" · ") : t("allUnbound");
  }

  // Physics engines faithfully ported from Swift (WhaleLife.swift & Swimming)
  function createSwimming() {
    return {
      direction: 0, strength: 0, lean: 0, phase: 0,
      effort: 0, lastScroll: -Infinity, lastFrame: null,
      get isActive() { return this.strength > 0.001 || Math.abs(this.lean) > 0.05; },
      push(deltaY, inverted, time) {
        const wheel = inverted ? deltaY : -deltaY;
        if (Math.abs(wheel) <= 0.01) return false;
        this.direction = wheel > 0 ? 1 : -1;
        this.effort = Math.min(1, Math.max(this.strength, 0.35 + Math.abs(wheel) / 14) + 0.08);
        this.strength = this.effort;
        this.lastScroll = time;
        if (this.lastFrame === null) this.lastFrame = time;
        return true;
      },
      advance(time) {
        const was = this.isActive;
        const dt = Math.min(0.05, Math.max(0, time - (this.lastFrame ?? time)));
        this.lastFrame = time;
        const fade = Math.min(1, Math.max(0, (time - this.lastScroll - 0.12) / 0.65));
        this.strength = this.effort * Math.pow(1 - fade, 2);
        this.lean += (-this.direction * 28 * this.strength - this.lean) * (1 - Math.exp(-12 * dt));
        this.phase = (this.phase + (12 + 10 * this.strength) * dt) % (2 * Math.PI);
        if (!this.isActive) { this.strength = 0; this.lean = 0; }
        return was || this.isActive;
      },
    };
  }

  function createMotion(idles, durations) {
    return {
      idles, durations,
      speed: 0, facing: 1, pitch: 0, phase: 0,
      idleAction: null, lastIdleAction: null, nextIdle: 3, idleStarted: 0, idleWeight: 0,
      prevPos: null, lastFrame: null, targetFacing: 1,
      noteInput(time) { this.nextIdle = time + 3; },
      triggerIdleNow(time) {
        if (this.idleAction) return;
        const choices = this.idles.filter(a => a !== this.lastIdleAction);
        const pick = choices[Math.floor(Math.random() * choices.length)] || this.idles[0];
        this.idleAction = pick;
        this.lastIdleAction = pick;
        this.idleStarted = time;
        this.nextIdle = time + (this.durations[pick] || 3.6) + 8 + Math.random() * 7;
      },
      advance(point, time, scrolling) {
        if (!this.prevPos || this.lastFrame === null) {
          this.prevPos = { ...point };
          this.lastFrame = time;
          this.noteInput(time);
          return;
        }
        const dt = Math.min(0.05, Math.max(0, time - this.lastFrame));
        const dx = point.x - this.prevPos.x;
        const dy = point.y - this.prevPos.y;
        const dist = Math.hypot(dx, dy);
        const moving = dist >= 0.5;
        const smoothing = 1 - Math.exp(-10 * dt);
        this.speed += ((moving ? Math.min(1600, dist / Math.max(dt, 0.001)) : 0) - this.speed) * smoothing;
        let targetPitch = 0;
        if (moving) {
          if (Math.abs(dx) > 0.5) this.targetFacing = dx > 0 ? -1 : 1;
          targetPitch = Math.max(-42, Math.min(42, dy * 1.4));
          this.noteInput(time);
        }
        if (moving || scrolling) {
          this.idleAction = null;
          this.idleWeight = 0;
        } else if (this.idleAction) {
          const dur = this.durations[this.idleAction] || 3.6;
          if (time >= this.idleStarted + dur) { this.idleAction = null; this.idleWeight = 0; }
        } else if (time >= this.nextIdle) {
          this.triggerIdleNow(time);
        }
        this.facing += (this.targetFacing - this.facing) * (1 - Math.exp(-14 * dt));
        this.pitch += (targetPitch - this.pitch) * (1 - Math.exp(-12 * dt));
        this.phase = (this.phase + (3.2 + Math.min(14, this.speed / 45)) * dt) % (2 * Math.PI);
        if (this.idleAction) this.idleWeight = Math.min(1, this.idleWeight + dt * 6);
        this.prevPos = { ...point };
        this.lastFrame = time;
      },
    };
  }

  const CAPTAIN_DUR = { scope: 3.8, map: 4.0, gull: 3.3, anchor: 3.8, flag: 3.0, tea: 3.6, swell: 2.4, sleep: 4.2 };
  const WHALE_DUR = { sway: 4, tailWave: 4, turn: 4, roll: 4, jump: 4 / 1.3, bubbles: 4 / 1.1, sleep: 4, flutter: 4 };
  const CAT_DUR = { glance: 3.2, wave: 3.0, groom: 3.6, scratch: 3.3, stretch: 3.4, roll: 3.5, chase: 3.8, sleep: 4.2 };
  const HAM_DUR = { wheel: 3.6, surprise: 2.9, snack: 3.7, nap: 4.2, roll: 3.3, wave: 3.0, wash: 3.4, stretch: 3.4 };

  const previewState = {
    point: { x: 280, y: 64 },
    prevPoint: { x: 280, y: 64 },
    clickedUntil: 0,
    clickDuration: 0.42,
    ripples: [],
    trail: [],
    swimming: createSwimming(),
    captain: createMotion(Object.keys(CAPTAIN_DUR), CAPTAIN_DUR),
    whale: createMotion(Object.keys(WHALE_DUR), WHALE_DUR),
    cat: createMotion(Object.keys(CAT_DUR), CAT_DUR),
    hamster: createMotion(Object.keys(HAM_DUR), HAM_DUR),
    sweepAnim: null,
  };

  function currentMotion() {
    if (state.selectedSkin === "builtin:2") return previewState.captain;
    if (state.selectedSkin === "builtin:1") return previewState.whale;
    if (state.selectedSkin === "builtin:5") return previewState.hamster;
    return previewState.cat;
  }

  function activeModifierEffect() {
    if (!state.modifierEffects) return 0;
    const combined = state.realMods | state.simMods;
    if (!combined) return 0;
    const idx = state.bindings.indexOf(combined);
    return idx >= 0 ? idx + 1 : 0; // 1=highlighter, 2=laser, 3=spotlight
  }

  function spriteFrameAt(boundsW, boundsH, point) {
    const x = point.x + 112 > boundsW ? point.x - 94 : point.x + 18;
    const centerY = Math.max(46, Math.min(boundsH - 46, point.y + 4));
    return { x, y: centerY - 38, w: 76, h: 76, midX: x + 38, midY: centerY };
  }

  // Draw 2x2 grid tile (top-down row/col)
  function drawGridTile(ctx, img, col, row, dx, dy, dw, dh) {
    if (!img) return;
    const sw = img.width / 2;
    const sh = img.height / 2;
    ctx.drawImage(img, col * sw, row * sh, sw, sh, dx, dy, dw, dh);
  }

  function drawCompanion(ctx, boundsW, boundsH, now) {
    if (state.selectedSkin === "builtin:0") return;
    const frame = spriteFrameAt(boundsW, boundsH, previewState.point);
    const clickRem = Math.max(0, previewState.clickedUntil - now);
    const sw = previewState.swimming;

    ctx.save();
    if (state.selectedSkin === "builtin:2") {
      // Captain A'du
      const m = previewState.captain;
      const clicked = clickRem > 0;
      const cProg = clicked ? Math.max(0, 1 - clickRem / 0.42) : 0;
      const bounce = 0.07 * Math.sin(2 * Math.PI * cProg);
      let angle = 0, bob = 0, mirror = m.facing >= 0 ? 1 : -1;
      let wake = Math.min(1, m.speed / 260);
      let tile = { img: "captain-helm.png", helm: true };

      if (clicked) {
        tile = { img: "captain-poses.png", col: 0, row: 0 };
        angle = 5 * Math.sin(Math.PI * cProg);
      } else if (sw.isActive) {
        angle = sw.direction > 0 ? -22 * sw.strength : 18 * sw.strength;
        bob = -sw.direction * 7 * sw.strength + 2 * Math.sin(sw.phase);
        wake = Math.max(wake, sw.strength);
      } else if (m.idleAction) {
        const dur = CAPTAIN_DUR[m.idleAction];
        const p = Math.min(1, (now - m.idleStarted) / dur);
        const map = {
          scope: ["captain-poses.png", 1, 0],
          map: ["captain-poses.png", 0, 1],
          sleep: ["captain-poses.png", 1, 1],
          gull: ["captain-harbor.png", 0, 0],
          anchor: ["captain-harbor.png", 1, 0],
          flag: ["captain-harbor.png", 0, 1],
          tea: ["captain-harbor.png", 1, 1],
        };
        if (m.idleAction === "swell") {
          bob = -14 * Math.sin(Math.PI * p);
          angle = -10 * Math.sin(2 * Math.PI * p);
          wake = 0.85;
        } else if (map[m.idleAction]) {
          const [img, col, row] = map[m.idleAction];
          tile = { img, col, row };
          bob = -2 * Math.sin(2 * Math.PI * p);
        }
      } else {
        const moveScale = Math.min(1, m.speed / 240);
        bob = -(1.2 * Math.sin(m.phase) * (0.3 + moveScale));
        angle = -m.pitch * 0.16;
      }

      ctx.translate(frame.midX, frame.midY + bob);
      ctx.scale(mirror, 1);
      ctx.rotate((angle * Math.PI) / 180);
      ctx.scale(1 + bounce, 1 - bounce);

      if (wake > 0.04) {
        for (let i = 0; i < 3; i++) {
          const u = ((m.phase / (2 * Math.PI)) + i / 3) % 1;
          const wx = frame.w * (0.28 + u * 0.30);
          const wy = frame.w * (0.36 - u * 0.06);
          ctx.strokeStyle = `rgba(31, 140, 176, ${0.8 * wake * (1 - u)})`;
          ctx.lineWidth = 1.4;
          ctx.beginPath();
          ctx.moveTo(wx, wy);
          ctx.lineTo(wx + 7, wy - 1);
          ctx.stroke();
        }
      }
      if (tile.helm || !state.images[tile.img]) {
        const img = state.images["captain-helm.png"];
        if (img) {
          const sx = img.width * 0.077, swi = img.width * 0.802;
          const dw = frame.w * 0.96, dh = dw * img.height / swi;
          ctx.drawImage(img, sx, 0, swi, img.height, -dw / 2, -dh * 0.56, dw, dh);
        }
      } else {
        drawGridTile(ctx, state.images[tile.img], tile.col, tile.row, -38, -38, 76, 76);
      }
    } else if (state.selectedSkin === "builtin:1") {
      // Chubby Whale
      const m = previewState.whale;
      const clicked = clickRem > 0;
      const img = state.images["whale-atlas-v1.png"];
      let bob = 0, angle = 0, mirror = m.facing >= 0 ? 1 : -1;
      if (sw.isActive) {
        angle = sw.direction > 0 ? -18 * sw.strength : 18 * sw.strength;
        bob = -sw.direction * 8 * sw.strength + 2 * Math.sin(sw.phase);
      } else if (m.idleAction) {
        const p = Math.min(1, (now - m.idleStarted) / WHALE_DUR[m.idleAction]);
        if (m.idleAction === "jump") bob = -24 * Math.sin(Math.PI * p);
        else if (m.idleAction === "roll") angle = -360 * p;
        else if (m.idleAction === "sway") angle = 18 * Math.sin(2 * Math.PI * p);
        else if (m.idleAction === "turn") mirror = Math.cos(2 * Math.PI * p) >= 0 ? 1 : -1;
        else bob = -4 * Math.sin(2 * Math.PI * p);
      } else {
        bob = -2 * Math.sin(m.phase);
        angle = -m.pitch * 0.25;
      }
      ctx.translate(frame.midX, frame.midY + bob);
      ctx.scale(mirror, 1);
      ctx.rotate((angle * Math.PI) / 180);
      if (img) {
        const swTile = img.width / 3;
        const shTile = img.height / 2;
        ctx.drawImage(img, clicked ? swTile : 0, 0, swTile, shTile, -38, -38, 76, 76);
      }
      if (m.idleAction === "bubbles") {
        ctx.fillStyle = "rgba(64, 153, 255, 0.7)";
        for (let i = 0; i < 3; i++) {
          const bp = ((now - m.idleStarted) * 0.9 + i * 0.28) % 1;
          ctx.beginPath();
          ctx.arc(-22 - bp * 10, -8 - bp * 30, 2.5 + bp * 3, 0, Math.PI * 2);
          ctx.fill();
        }
      }
    } else if (state.selectedSkin === "builtin:3" || state.selectedSkin === "builtin:5" || state.selectedSkin.startsWith("custom:")) {
      const isHam = state.selectedSkin === "builtin:5";
      const isCustom = state.selectedSkin.startsWith("custom:");
      const m = isHam ? previewState.hamster : previewState.cat;
      const prefix = isHam ? "hamster" : "white-cat";
      const durMap = isHam ? HAM_DUR : CAT_DUR;
      let mirror = m.facing >= 0 ? 1 : -1;
      let bob = 0, angle = 0;
      let spriteIdx = 0;

      if (clickRem > 0) {
        spriteIdx = 1;
        const p = 1 - clickRem / 0.42;
        bob = -4 * Math.sin(Math.PI * p);
        angle = 5 * Math.sin(Math.PI * p);
      } else if (sw.isActive) {
        spriteIdx = sw.direction > 0 ? 2 : 3;
        bob = -sw.direction * 6 * sw.strength;
        angle = sw.direction > 0 ? -8 * sw.strength : 8 * sw.strength;
      } else if (m.idleAction) {
        const idx = Object.keys(durMap).indexOf(m.idleAction);
        spriteIdx = 4 + Math.max(0, idx);
        const p = Math.min(1, (now - m.idleStarted) / durMap[m.idleAction]);
        bob = -3 * Math.sin(2 * Math.PI * p);
      } else if (m.speed > 15) {
        bob = -Math.abs(Math.sin(m.phase * 1.4)) * 3;
      }

      ctx.translate(frame.midX, frame.midY + bob);
      ctx.scale(mirror, 1);
      ctx.rotate((angle * Math.PI) / 180);

      if (isCustom) {
        const custom = state.customSkins.find(s => s.ref === state.selectedSkin);
        if (custom && custom.img) {
          const scale = Math.min(76 / custom.img.width, 76 / custom.img.height);
          const w = custom.img.width * scale, h = custom.img.height * scale;
          ctx.drawImage(custom.img, -w / 2, -h / 2, w, h);
        }
      } else {
        const sheetName = spriteIdx < 4 ? `${prefix}-basic.png` : spriteIdx < 8 ? `${prefix}-idle-1.png` : `${prefix}-idle-2.png`;
        const tile = spriteIdx % 4;
        drawGridTile(ctx, state.images[sheetName], tile % 2, Math.floor(tile / 2), -38, -38, 76, 76);
      }
    }
    ctx.restore();
  }

  function renderPreview(now) {
    const canvas = document.getElementById("previewCanvas");
    if (!canvas) return;
    const rect = canvas.parentElement.getBoundingClientRect();
    const dpr = window.devicePixelRatio || 1;
    const w = Math.max(300, Math.round(rect.width));
    const h = 124;
    if (canvas.width !== w * dpr || canvas.height !== h * dpr) {
      canvas.width = w * dpr;
      canvas.height = h * dpr;
    }
    const ctx = canvas.getContext("2d");
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    ctx.clearRect(0, 0, w, h);

    if (!state.enabled) {
      document.getElementById("previewStatusBadge").textContent = t("idlePaused");
      return;
    }

    // Update sweep automation if active
    if (previewState.sweepAnim) {
      const sa = previewState.sweepAnim;
      const u = (now - sa.start) / sa.dur;
      if (u >= 1) {
        previewState.sweepAnim = null;
      } else {
        const ease = 0.5 - 0.5 * Math.cos(2 * Math.PI * u);
        previewState.point.x = 130 + (w - 250) * ease;
        previewState.point.y = 66 + 10 * Math.sin(2 * Math.PI * u);
      }
    }

    const eff = activeModifierEffect();
    if (Math.hypot(previewState.point.x - previewState.prevPoint.x, previewState.point.y - previewState.prevPoint.y) > 0.5) {
      if (eff === 1 || eff === 2) {
        previewState.trail.push({
          from: { ...previewState.prevPoint },
          to: { ...previewState.point },
          start: now,
          effect: eff,
        });
        if (previewState.trail.length > 200) previewState.trail.shift();
      }
      previewState.prevPoint = { ...previewState.point };
    }

    previewState.swimming.advance(now);
    const m = currentMotion();
    m.advance(previewState.point, now, previewState.swimming.isActive);
    previewState.trail = previewState.trail.filter(seg => now - seg.start < (seg.effect === 1 ? 1.4 : 0.7));
    previewState.ripples = previewState.ripples.filter(rp => now - rp.start < 0.48);

    // Spotlight overlay
    if (eff === 3) {
      ctx.save();
      ctx.fillStyle = "rgba(0, 0, 0, 0.45)";
      ctx.beginPath();
      ctx.rect(0, 0, w, h);
      ctx.arc(previewState.point.x, previewState.point.y, 68, 0, Math.PI * 2, true);
      ctx.fill("evenodd");
      ctx.restore();
    }

    // Highlighter / Laser trails
    for (const seg of previewState.trail) {
      const dur = seg.effect === 1 ? 1.4 : 0.7;
      const alpha = Math.max(0, 1 - (now - seg.start) / dur);
      ctx.save();
      ctx.lineCap = "round";
      ctx.lineWidth = seg.effect === 1 ? 22 : 4;
      ctx.strokeStyle = seg.effect === 1
        ? `rgba(255, 209, 0, ${alpha * 0.38})`
        : `rgba(255, 59, 48, ${alpha * 0.95})`;
      ctx.beginPath();
      ctx.moveTo(seg.from.x, seg.from.y);
      ctx.lineTo(seg.to.x, seg.to.y);
      ctx.stroke();
      ctx.restore();
    }

    // Focus Halo (with clear center hole)
    const pal = PALETTES[state.palette];
    if (state.focus) {
      const radius = state.diameter / 2;
      ctx.save();
      ctx.beginPath();
      ctx.arc(previewState.point.x, previewState.point.y, radius, 0, Math.PI * 2);
      ctx.arc(previewState.point.x, previewState.point.y, 9, 0, Math.PI * 2, true);
      ctx.fillStyle = pal.css;
      ctx.globalAlpha = state.opacity;
      ctx.fill("evenodd");
      ctx.globalAlpha = 0.32;
      ctx.strokeStyle = "#000";
      ctx.lineWidth = 3;
      ctx.beginPath();
      ctx.arc(previewState.point.x, previewState.point.y, Math.max(10, radius - 1), 0, Math.PI * 2);
      ctx.stroke();
      ctx.globalAlpha = 0.95;
      ctx.strokeStyle = pal.css;
      ctx.lineWidth = 1.5;
      ctx.stroke();
      ctx.restore();
    }

    // Companion Sprite
    drawCompanion(ctx, w, h, now);

    // Hotspot ring + laser dot
    if (state.focus) {
      const p = previewState.point;
      ctx.save();
      ctx.strokeStyle = "#fff";
      ctx.lineWidth = 4;
      ctx.beginPath();
      ctx.arc(p.x, p.y, 6, 0, Math.PI * 2);
      ctx.moveTo(p.x - 16, p.y); ctx.lineTo(p.x - 10, p.y);
      ctx.moveTo(p.x, p.y - 16); ctx.lineTo(p.x, p.y - 10);
      ctx.stroke();
      ctx.strokeStyle = "#000";
      ctx.lineWidth = 1.5;
      ctx.stroke();
      ctx.restore();
    }
    if (eff === 2) {
      ctx.fillStyle = "#ff3b30";
      ctx.beginPath();
      ctx.arc(previewState.point.x, previewState.point.y, 3, 0, Math.PI * 2);
      ctx.fill();
    }

    // Click Ripples
    for (const rp of previewState.ripples) {
      const prog = Math.min(1, (now - rp.start) / 0.48);
      const r = 10 + (state.diameter * 0.7) * (1 - Math.pow(1 - prog, 2));
      ctx.save();
      ctx.strokeStyle = rp.right ? `rgba(255, 45, 85, ${1 - prog})` : pal.css;
      ctx.globalAlpha = 1 - prog;
      ctx.lineWidth = 4 * (1 - prog) + 1;
      ctx.beginPath();
      ctx.arc(rp.x, rp.y, r, 0, Math.PI * 2);
      ctx.stroke();
      ctx.restore();
    }

    // Native Arrow Cursor Silhouette
    const p = previewState.point;
    ctx.save();
    ctx.translate(p.x, p.y);
    ctx.fillStyle = "#000";
    ctx.strokeStyle = "#fff";
    ctx.lineWidth = 1.5;
    ctx.beginPath();
    ctx.moveTo(0, 0);
    ctx.lineTo(0, 17);
    ctx.lineTo(4.2, 13.4);
    ctx.lineTo(7.4, 20);
    ctx.lineTo(9.8, 18.8);
    ctx.lineTo(6.6, 12.2);
    ctx.lineTo(12, 12.2);
    ctx.closePath();
    ctx.fill();
    ctx.stroke();
    ctx.restore();

    // Update badge
    const badge = document.getElementById("previewStatusBadge");
    if (previewState.clickedUntil > now) badge.textContent = "Click Pose";
    else if (previewState.swimming.isActive) badge.textContent = previewState.swimming.direction > 0 ? "Scroll Up" : "Scroll Down";
    else if (m.idleAction) badge.textContent = `Idle: ${m.idleAction}`;
    else if (eff) badge.textContent = [t("effectHighlighter"), t("effectLaser"), t("effectSpotlight")][eff - 1];
    else badge.textContent = t("statusHint");
  }

  function drawThumbPlaceholder(ctx, failed) {
    ctx.save();
    ctx.strokeStyle = failed ? "rgba(217, 72, 72, 0.5)" : "rgba(120, 145, 160, 0.35)";
    ctx.lineWidth = 2;
    ctx.beginPath();
    ctx.arc(46, 46, 18, 0, Math.PI * 2);
    ctx.stroke();
    ctx.fillStyle = failed ? "rgba(217, 72, 72, 0.75)" : "rgba(120, 145, 160, 0.7)";
    ctx.font = "600 12px -apple-system, sans-serif";
    ctx.textAlign = "center";
    ctx.textBaseline = "middle";
    ctx.fillText(failed ? "!" : "…", 46, 46);
    ctx.restore();
  }

  function renderSkinCardThumb(canvas, ref) {
    canvas.dataset.skinRef = ref;
    const ctx = canvas.getContext("2d");
    const dpr = window.devicePixelRatio || 1;
    canvas.width = 92 * dpr;
    canvas.height = 92 * dpr;
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    ctx.clearRect(0, 0, 92, 92);

    if (ref === "builtin:2") {
      const img = state.images["captain-helm.png"];
      if (!img) { drawThumbPlaceholder(ctx, state.failedAssets.has("captain-helm.png")); return; }
      const sx = img.width * 0.077, sw = img.width * 0.802;
      const scale = Math.min(88 / img.height, 84 / sw);
      const dw = sw * scale, dh = img.height * scale;
      ctx.drawImage(img, sx, 0, sw, img.height, (92 - dw) / 2, (92 - dh) / 2, dw, dh);
    } else if (ref === "builtin:1") {
      const img = state.images["whale-atlas-v1.png"];
      if (!img) { drawThumbPlaceholder(ctx, state.failedAssets.has("whale-atlas-v1.png")); return; }
      ctx.drawImage(img, 0, 0, img.width / 3, img.height / 2, 4, 4, 84, 84);
    } else if (ref === "builtin:3") {
      const img = state.images["white-cat-basic.png"];
      if (!img) { drawThumbPlaceholder(ctx, state.failedAssets.has("white-cat-basic.png")); return; }
      drawGridTile(ctx, img, 0, 0, 4, 4, 84, 84);
    } else if (ref === "builtin:5") {
      const img = state.images["hamster-basic.png"];
      if (!img) { drawThumbPlaceholder(ctx, state.failedAssets.has("hamster-basic.png")); return; }
      drawGridTile(ctx, img, 0, 0, 4, 4, 84, 84);
    } else if (ref.startsWith("custom:")) {
      const custom = state.customSkins.find(s => s.ref === ref);
      if (custom && custom.img) {
        const scale = Math.min(82 / custom.img.width, 82 / custom.img.height);
        const w = custom.img.width * scale, h = custom.img.height * scale;
        ctx.drawImage(custom.img, (92 - w) / 2, (92 - h) / 2, w, h);
      }
    }
  }

  function makeCard(ref) {
    const btn = document.createElement("button");
    btn.type = "button";
    const isSel = ref !== "action:diy" && ref === state.selectedSkin;
    btn.className = "skin-card" + (isSel ? " selected" : "");
    if (ref !== "action:diy") btn.setAttribute("aria-pressed", isSel ? "true" : "false");
    btn.title = skinTitle(ref);

    const thumb = document.createElement("div");
    thumb.className = "skin-thumb";
    if (ref === "builtin:0") {
      thumb.innerHTML = '<span class="skin-glyph none">⊘</span>';
    } else if (ref === "action:diy") {
      thumb.innerHTML = '<span class="skin-glyph">⊕</span>';
    } else {
      const c = document.createElement("canvas");
      thumb.appendChild(c);
      renderSkinCardThumb(c, ref);
    }
    const label = document.createElement("span");
    label.className = "skin-card-title";
    label.textContent = skinTitle(ref);
    btn.appendChild(thumb);
    btn.appendChild(label);

    btn.addEventListener("click", () => {
      if (ref === "action:diy") {
        openWorkshop();
      } else {
        state.selectedSkin = ref;
        syncUI();
      }
    });
    return btn;
  }

  function rebuildSkinGrids() {
    const primary = document.getElementById("primarySkinsGrid");
    const extra = document.getElementById("extraSkinsGrid");
    primary.innerHTML = "";
    extra.innerHTML = "";

    const primaryRefs = ["builtin:0", ...state.pinned];
    primaryRefs.forEach(ref => primary.appendChild(makeCard(ref)));

    const allBuiltins = ["builtin:2", "builtin:1", "builtin:3", "builtin:5"];
    const extraRefs = [
      ...allBuiltins,
      ...state.customSkins.map(s => s.ref),
      "action:diy",
    ].filter(r => !state.pinned.includes(r));

    extraRefs.forEach(ref => extra.appendChild(makeCard(ref)));
    extra.hidden = !state.expanded;
  }

  function rebuildSelectors() {
    document.querySelectorAll("[data-effect-index]").forEach(sel => {
      const idx = Number(sel.dataset.effectIndex);
      const selected = state.bindings[idx];
      sel.innerHTML = "";
      CHORD_CHOICES.forEach(mask => {
        const opt = document.createElement("option");
        opt.value = String(mask);
        opt.textContent = chordTitle(mask);
        opt.disabled = mask !== 0 && mask !== selected && state.bindings.includes(mask);
        if (mask === selected) opt.selected = true;
        sel.appendChild(opt);
      });
    });

    const palSel = document.getElementById("paletteSelect");
    palSel.innerHTML = "";
    PALETTES.forEach((p, idx) => {
      const opt = document.createElement("option");
      opt.value = String(idx);
      opt.textContent = state.lang === "zh" ? p.zh : p.en;
      if (idx === state.palette) opt.selected = true;
      palSel.appendChild(opt);
    });
    document.getElementById("paletteDot").style.background = PALETTES[state.palette].hex;
  }

  function syncUI() {
    document.querySelectorAll("[data-i18n]").forEach(el => {
      const key = el.dataset.i18n;
      if (key === "gatekeeperDesc" || key === "controlsDesc") {
        el.innerHTML = t(key);
      } else {
        el.textContent = t(key);
      }
    });
    document.getElementById("pauseLabel").textContent = state.enabled ? t("pauseEffects") : t("resumeEffects");
    document.getElementById("pauseIcon").textContent = state.enabled ? "❚❚" : "▶";
    const moreBtn = document.getElementById("moreSkinsBtn");
    moreBtn.textContent = state.expanded ? t("collapseSkins") : t("moreSkins");
    moreBtn.setAttribute("aria-expanded", state.expanded ? "true" : "false");
    const cfgBtn = document.getElementById("configureModifiersBtn");
    const bindingHidden = document.getElementById("bindingArea").hidden;
    cfgBtn.textContent = bindingHidden ? t("configureKeys") : t("hideKeys");
    cfgBtn.setAttribute("aria-expanded", bindingHidden ? "false" : "true");
    document.getElementById("bindingSummary").textContent = bindingsSummary();

    const activeText = document.getElementById("activeSkinText");
    const primaryRefs = ["builtin:0", ...state.pinned];
    activeText.hidden = primaryRefs.includes(state.selectedSkin);
    activeText.textContent = `${t("activePrefix")}${skinTitle(state.selectedSkin)}`;

    document.getElementById("diameterValue").textContent = `${state.diameter} pt`;
    document.getElementById("opacityValue").textContent = `${Math.round(state.opacity * 100)}%`;
    document.getElementById("aboutLangSelect").value = state.lang;

    rebuildSelectors();
    rebuildSkinGrids();
    if (!document.getElementById("workshopModal").hidden) renderWorkshop();
  }

  function setWorkshopAlert(msg) {
    const el = document.getElementById("wsAlert");
    if (!el) return;
    if (!msg) {
      el.hidden = true;
      el.textContent = "";
    } else {
      el.textContent = msg;
      el.hidden = false;
    }
  }

  function renderWorkshop() {
    const tbody = document.getElementById("wsTableBody");
    tbody.innerHTML = "";
    const rows = ["builtin:2", "builtin:1", "builtin:3", "builtin:5", ...state.customSkins.map(s => s.ref)];
    if (!rows.includes(state.wsSelected)) state.wsSelected = rows[0];

    rows.forEach((ref, idx) => {
      const tr = document.createElement("tr");
      const isSelected = ref === state.wsSelected;
      if (isSelected) tr.className = "selected";
      tr.tabIndex = 0;
      tr.setAttribute("role", "row");
      tr.setAttribute("aria-selected", isSelected ? "true" : "false");
      const custom = state.customSkins.find(s => s.ref === ref);
      const pinIdx = state.pinned.indexOf(ref);
      const titleCell = (ref === state.selectedSkin ? "✓  " : "") + skinTitle(ref);
      const typeCell = custom ? t("singleType") : t("builtinType");
      const pinCell = pinIdx >= 0 ? `${t("slotPrefix")}${pinIdx + 1}` : "";
      [titleCell, typeCell, pinCell].forEach(val => {
        const td = document.createElement("td");
        td.textContent = val;
        tr.appendChild(td);
      });
      tr.addEventListener("click", () => {
        state.wsSelected = ref;
        renderWorkshop();
      });
      tr.addEventListener("dblclick", () => {
        state.selectedSkin = ref;
        syncUI();
      });
      tr.addEventListener("keydown", e => {
        if (e.key === "ArrowDown" && idx + 1 < rows.length) {
          e.preventDefault();
          state.wsSelected = rows[idx + 1];
          renderWorkshop();
          tbody.children[idx + 1]?.focus();
        } else if (e.key === "ArrowUp" && idx > 0) {
          e.preventDefault();
          state.wsSelected = rows[idx - 1];
          renderWorkshop();
          tbody.children[idx - 1]?.focus();
        } else if (e.key === "Enter" || e.key === " ") {
          e.preventDefault();
          state.wsSelected = ref;
          state.selectedSkin = ref;
          syncUI();
        }
      });
      tbody.appendChild(tr);
    });

    const c = document.getElementById("wsThumbCanvas");
    renderSkinCardThumb(c, state.wsSelected);

    const isPinned = state.pinned.includes(state.wsSelected);
    const isCustom = state.wsSelected.startsWith("custom:");
    document.getElementById("wsPinBtn").disabled = isPinned;
    document.getElementById("wsPinBtn").textContent = isPinned ? t("wsPinned") : t("wsPin");
    document.getElementById("wsDeleteBtn").disabled = !isCustom;

    document.getElementById("wsDetailText").textContent =
      `${skinTitle(state.wsSelected)}\n${isCustom ? t("singleType") : t("builtinType")}\n${t("wsNote")}`;
  }

  function modalFocusableElements() {
    const win = document.querySelector(".workshop-window");
    if (!win) return [];
    return Array.from(win.querySelectorAll('button:not(:disabled), a[href], input:not(:disabled), [tabindex]:not([tabindex="-1"])'))
      .filter(el => el.offsetParent !== null || getComputedStyle(el).position === "fixed");
  }

  function openWorkshop() {
    state.lastFocusedBeforeModal = document.activeElement;
    setWorkshopAlert("");
    document.getElementById("workshopModal").hidden = false;
    renderWorkshop();
    const closeBtn = document.getElementById("wsCloseBtn");
    if (closeBtn) closeBtn.focus();
  }
  function closeWorkshop() {
    const modal = document.getElementById("workshopModal");
    if (modal.hidden) return;
    modal.hidden = true;
    setWorkshopAlert("");
    if (state.lastFocusedBeforeModal && typeof state.lastFocusedBeforeModal.focus === "function") {
      state.lastFocusedBeforeModal.focus();
    }
    state.lastFocusedBeforeModal = null;
  }

  function wireEvents() {
    document.querySelectorAll("[data-lang-btn]").forEach(btn => {
      btn.addEventListener("click", () => {
        state.lang = btn.dataset.langBtn;
        document.querySelectorAll("[data-lang-btn]").forEach(b => b.classList.toggle("active", b === btn));
        syncUI();
      });
    });

    document.getElementById("aboutLangSelect").addEventListener("change", e => {
      state.lang = e.target.value;
      document.querySelectorAll("[data-lang-btn]").forEach(b => b.classList.toggle("active", b.dataset.langBtn === state.lang));
      syncUI();
    });

    document.querySelectorAll("[data-theme-btn]").forEach(btn => {
      btn.addEventListener("click", () => {
        state.theme = btn.dataset.themeBtn;
        document.body.classList.toggle("theme-dark", state.theme === "dark");
        document.querySelectorAll("[data-theme-btn]").forEach(b => b.classList.toggle("active", b === btn));
      });
    });

    document.querySelectorAll("[data-page-btn]").forEach(btn => {
      btn.addEventListener("click", () => {
        state.page = btn.dataset.pageBtn;
        document.querySelectorAll("[data-page-btn]").forEach(b => b.classList.toggle("active", b === btn));
        document.querySelectorAll("[data-page]").forEach(p => p.classList.toggle("active", p.dataset.page === state.page));
      });
    });

    document.getElementById("pauseBtn").addEventListener("click", () => { state.enabled = !state.enabled; syncUI(); });
    document.getElementById("moreSkinsBtn").addEventListener("click", () => { state.expanded = !state.expanded; syncUI(); });
    document.getElementById("configureModifiersBtn").addEventListener("click", () => {
      const area = document.getElementById("bindingArea");
      area.hidden = !area.hidden;
      syncUI();
    });

    document.getElementById("toggleFocus").addEventListener("change", e => { state.focus = e.target.checked; });
    document.getElementById("toggleRipples").addEventListener("change", e => { state.ripples = e.target.checked; });
    document.getElementById("toggleModifiers").addEventListener("change", e => { state.modifierEffects = e.target.checked; });
    document.getElementById("naturalScrollToggle").addEventListener("change", e => { state.naturalScroll = e.target.checked; });

    document.querySelectorAll("[data-effect-index]").forEach(sel => {
      sel.addEventListener("change", e => {
        state.bindings[Number(sel.dataset.effectIndex)] = Number(e.target.value);
        syncUI();
      });
    });

    document.getElementById("paletteSelect").addEventListener("change", e => {
      state.palette = Number(e.target.value);
      syncUI();
    });
    document.getElementById("diameterSlider").addEventListener("input", e => {
      state.diameter = Number(e.target.value);
      document.getElementById("diameterValue").textContent = `${state.diameter} pt`;
    });
    document.getElementById("opacitySlider").addEventListener("input", e => {
      state.opacity = Number(e.target.value) / 100;
      document.getElementById("opacityValue").textContent = `${e.target.value}%`;
    });

    // Live Preview Canvas Mouse/Wheel
    const wrap = document.getElementById("previewWrap");
    wrap.addEventListener("mousemove", e => {
      const rect = wrap.getBoundingClientRect();
      previewState.sweepAnim = null;
      previewState.point.x = Math.max(12, Math.min(rect.width - 12, e.clientX - rect.left));
      previewState.point.y = Math.max(12, Math.min(rect.height - 12, e.clientY - rect.top));
    });
    wrap.addEventListener("mousedown", e => {
      const now = performance.now() / 1000;
      previewState.clickedUntil = now + 0.42;
      currentMotion().noteInput(now);
      if (state.ripples) {
        previewState.ripples.push({ x: previewState.point.x, y: previewState.point.y, start: now, right: e.button === 2 });
      }
    });
    wrap.addEventListener("contextmenu", e => e.preventDefault());
    wrap.addEventListener("wheel", e => {
      e.preventDefault();
      const now = performance.now() / 1000;
      if (previewState.swimming.push(e.deltaY, state.naturalScroll, now)) {
        currentMotion().noteInput(now);
      }
    }, { passive: false });

    // Real Keyboard Modifier Detection
    function updateRealMods(e) {
      state.realMods = (e.ctrlKey ? 1 : 0) | (e.altKey ? 2 : 0) | (e.metaKey ? 4 : 0) | (e.shiftKey ? 8 : 0);
    }
    window.addEventListener("keydown", updateRealMods);
    window.addEventListener("keyup", updateRealMods);

    // Quick Simulation Buttons
    document.getElementById("btnSimMove").addEventListener("click", () => {
      previewState.sweepAnim = { start: performance.now() / 1000, dur: 1.5 };
    });
    document.getElementById("btnSimClick").addEventListener("click", () => {
      const now = performance.now() / 1000;
      previewState.clickedUntil = now + 0.42;
      currentMotion().noteInput(now);
      if (state.ripples) previewState.ripples.push({ x: previewState.point.x, y: previewState.point.y, start: now, right: false });
    });
    document.getElementById("btnSimRightClick").addEventListener("click", () => {
      const now = performance.now() / 1000;
      previewState.clickedUntil = now + 0.42;
      currentMotion().noteInput(now);
      if (state.ripples) previewState.ripples.push({ x: previewState.point.x, y: previewState.point.y, start: now, right: true });
    });
    document.getElementById("btnSimScrollUp").addEventListener("click", () => {
      const now = performance.now() / 1000;
      previewState.swimming.push(-14, false, now);
      currentMotion().noteInput(now);
    });
    document.getElementById("btnSimScrollDown").addEventListener("click", () => {
      const now = performance.now() / 1000;
      previewState.swimming.push(14, false, now);
      currentMotion().noteInput(now);
    });
    document.getElementById("btnSimIdle").addEventListener("click", () => {
      const now = performance.now() / 1000;
      const m = currentMotion();
      m.idleAction = null;
      m.triggerIdleNow(now);
    });
    document.querySelectorAll("[data-sim-mod]").forEach(btn => {
      btn.addEventListener("click", () => {
        const bit = Number(btn.dataset.simMod);
        state.simMods ^= bit;
        btn.classList.toggle("active", (state.simMods & bit) !== 0);
      });
    });

    // Workshop Modal
    const workshopModal = document.getElementById("workshopModal");
    document.getElementById("openWorkshopBtn").addEventListener("click", openWorkshop);
    document.getElementById("wsCloseBtn").addEventListener("click", closeWorkshop);
    document.getElementById("wsCloseDot").addEventListener("click", closeWorkshop);
    workshopModal.addEventListener("click", e => {
      if (e.target === workshopModal) closeWorkshop();
    });
    window.addEventListener("keydown", e => {
      if (workshopModal.hidden) return;
      if (e.key === "Escape") {
        e.preventDefault();
        closeWorkshop();
      } else if (e.key === "Tab") {
        const focusables = modalFocusableElements();
        if (!focusables.length) return;
        const first = focusables[0];
        const last = focusables[focusables.length - 1];
        if (e.shiftKey && (document.activeElement === first || !workshopModal.contains(document.activeElement))) {
          e.preventDefault();
          last.focus();
        } else if (!e.shiftKey && document.activeElement === last) {
          e.preventDefault();
          first.focus();
        }
      }
    });
    document.getElementById("wsUseBtn").addEventListener("click", () => {
      state.selectedSkin = state.wsSelected;
      syncUI();
    });
    document.getElementById("wsPinBtn").addEventListener("click", () => {
      if (!state.pinned.includes(state.wsSelected)) {
        state.pinned[1] = state.wsSelected;
        syncUI();
      }
    });
    document.getElementById("wsDeleteBtn").addEventListener("click", () => {
      const idx = state.customSkins.findIndex(s => s.ref === state.wsSelected);
      if (idx >= 0) {
        const [removed] = state.customSkins.splice(idx, 1);
        if (removed.objectUrl) URL.revokeObjectURL(removed.objectUrl);
        state.pinned = state.pinned.map((r, i) => (r === removed.ref ? (i === 0 ? "builtin:2" : "builtin:1") : r));
        if (state.selectedSkin === removed.ref) state.selectedSkin = "builtin:0";
        state.wsSelected = "builtin:2";
        setWorkshopAlert("");
        syncUI();
      }
    });
    document.getElementById("wsPngInput").addEventListener("change", async e => {
      const file = e.target.files?.[0];
      e.target.value = "";
      if (!file) return;
      setWorkshopAlert("");
      if (file.size > 10 * 1024 * 1024) {
        setWorkshopAlert(t("errTooLarge"));
        return;
      }
      const isPngNameOrType = /\.png$/i.test(file.name) || file.type === "image/png";
      let isPngHeader = false;
      try {
        const bytes = new Uint8Array(await file.slice(0, 8).arrayBuffer());
        isPngHeader = bytes.length === 8 &&
          bytes[0] === 0x89 && bytes[1] === 0x50 && bytes[2] === 0x4E && bytes[3] === 0x47 &&
          bytes[4] === 0x0D && bytes[5] === 0x0A && bytes[6] === 0x1A && bytes[7] === 0x0A;
      } catch (_) {
        isPngHeader = false;
      }
      if (!isPngNameOrType || !isPngHeader) {
        setWorkshopAlert(t("errNotPng"));
        return;
      }
      const url = URL.createObjectURL(file);
      const img = new Image();
      img.onload = () => {
        const w = img.naturalWidth, h = img.naturalHeight;
        if (w < 32 || h < 32 || w > 2048 || h > 2048) {
          URL.revokeObjectURL(url);
          setWorkshopAlert(t("errBadDimensions"));
          return;
        }
        const ref = `custom:${Date.now()}`;
        const name = file.name.replace(/\.png$/i, "").slice(0, 24) || "Custom PNG";
        state.customSkins.push({ ref, name, img, objectUrl: url });
        state.selectedSkin = ref;
        state.wsSelected = ref;
        state.expanded = true;
        syncUI();
      };
      img.onerror = () => {
        URL.revokeObjectURL(url);
        setWorkshopAlert(t("errDecodeFailed"));
      };
      img.src = url;
    });
  }

  function loop() {
    renderPreview(performance.now() / 1000);
    requestAnimationFrame(loop);
  }

  const params = new URLSearchParams(window.location.search);
  if (params.get("lang") === "zh" || params.get("lang") === "en") {
    state.lang = params.get("lang");
    document.querySelectorAll("[data-lang-btn]").forEach(b => b.classList.toggle("active", b.dataset.langBtn === state.lang));
  }
  if (params.get("theme") === "dark" || params.get("theme") === "light") {
    state.theme = params.get("theme");
    document.body.classList.toggle("theme-dark", state.theme === "dark");
    document.querySelectorAll("[data-theme-btn]").forEach(b => b.classList.toggle("active", b.dataset.themeBtn === state.theme));
  }
  wireEvents();
  syncUI();
  loop();
  startAssetLoading();
})();
