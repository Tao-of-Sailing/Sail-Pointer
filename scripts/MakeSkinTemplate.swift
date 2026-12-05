import AppKit
let project = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
let output = URL(fileURLWithPath: CommandLine.arguments[2], isDirectory: true)
try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
let blank = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 1024, pixelsHigh: 1024, bitsPerSample: 8,
    samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
memset(blank.bitmapData!, 0, blank.bytesPerRow * blank.pixelsHigh)
let bytes = blank.representation(using: .png, properties: [:])!
for name in ["basic.png", "idle-1.png", "idle-2.png"] { try bytes.write(to: output.appendingPathComponent(name)) }
let sample = output.appendingPathComponent("小白猫示例", isDirectory: true)
try FileManager.default.createDirectory(at: sample, withIntermediateDirectories: true)
for (source, target) in [("基础交互.png", "basic.png"), ("待机一.png", "idle-1.png"), ("待机二.png", "idle-2.png")] {
    try Data(contentsOf: project.appendingPathComponent("assets/white-cat-concepts/" + source)).write(to: sample.appendingPathComponent(target))
}
// Export the existing transparent default tile. Never use the opaque user reference as a skin template.
let singleFolder = output.appendingPathComponent("单图模板", isDirectory: true)
try FileManager.default.createDirectory(at: singleFolder, withIntermediateDirectories: true)
let single = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 512, pixelsHigh: 512, bitsPerSample: 8,
    samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
memset(single.bitmapData!, 0, single.bytesPerRow * single.pixelsHigh)
try single.representation(using: .png, properties: [:])!.write(to: singleFolder.appendingPathComponent("空白透明画布.png"))
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: single)
let cat = NSImage(contentsOf: project.appendingPathComponent("assets/white-cat-concepts/基础交互.png"))!
let tile = NSRect(x: 0, y: cat.size.height / 2, width: cat.size.width / 2, height: cat.size.height / 2)
cat.draw(in: NSRect(x: 0, y: 0, width: 512, height: 512), from: tile, operation: .sourceOver, fraction: 1)
NSGraphicsContext.restoreGraphicsState()
try single.representation(using: .png, properties: [:])!.write(to: singleFolder.appendingPathComponent("小白猫-透明单图.png"))
let guide = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 1200, pixelsHigh: 500, bitsPerSample: 8,
    samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: guide)
NSColor(calibratedRed: 0.94, green: 0.97, blue: 1, alpha: 1).setFill(); NSRect(x: 0, y: 0, width: 1200, height: 500).fill()
let labels = [["默认／移动基准", "点击", "向上滚动", "向下滚动"], ["待机 1", "待机 2", "待机 3", "待机 4"], ["待机 5", "待机 6", "待机 7", "待机 8"]]
for (sheet, name) in ["basic.png", "idle-1.png", "idle-2.png"].enumerated() {
    let x = CGFloat(sheet * 390 + 25)
    name.draw(at: NSPoint(x: x, y: 440), withAttributes: [.font: NSFont.systemFont(ofSize: 27, weight: .semibold), .foregroundColor: NSColor.black])
    for cell in 0..<4 {
        let rect = NSRect(x: x + CGFloat(cell % 2) * 172, y: 240 - CGFloat(cell / 2) * 172, width: 168, height: 168)
        NSColor.white.setFill(); rect.fill(); NSColor.gray.setStroke(); NSBezierPath(rect: rect).stroke()
        labels[sheet][cell].draw(at: NSPoint(x: rect.minX + 16, y: rect.midY), withAttributes: [.font: NSFont.systemFont(ofSize: 20), .foregroundColor: NSColor.black])
    }
}
"这张是槽位说明，请勿当作角色图片导入。三张空白 PNG 不含格线，角色需保持相同比例与留白。".draw(at: NSPoint(x: 25, y: 20), withAttributes: [.font: NSFont.systemFont(ofSize: 20), .foregroundColor: NSColor.darkGray])
try guide.representation(using: .png, properties: [:])!.write(to: output.appendingPathComponent("槽位说明.png"))
let instructions = """
# 随指而行 DIY 皮肤模板

## 快速参考

「单图模板/小白猫-透明单图.png」是小白喵喵从透明动作图集导出的单图示例，背景透明，不使用带白底的原始参考图。可以直接选择「导入 PNG…」导入。

「单图模板/空白透明画布.png」是 512×512 空白透明画布，请画入角色后再导入。猫身体本身是白色，周围留白透明；查看软件可能把透明区域显示为白色，请以透明棋盘或深色底预览为准。

小白喵喵图集放在「小白猫示例」目录，包含可直接导入的三张图片。在应用的「皮肤工坊」选择「导入动作模板…」，选中该文件夹，即可预览和命名。

## 制作完整模板

1. 在绘图工具中编辑根目录的 basic.png、idle-1.png、idle-2.png。它们是 1024×1024 的空白透明画布。
2. 每张按 2×2 排列。角色要完整，保持一致比例、基础朝向和约 10% 的透明留白。不要把格线、文字或底色画进去。
3. basic.png：左上默认／移动基准，右上点击，左下向上滚动，右下向下滚动。
4. idle-1.png：依次为待机 1—4；idle-2.png：依次为待机 5—8。按左上、右上、左下、右下读取。
5. 导出 PNG，文件名保持不变。三张需同尺寸，边长为 512—2048 px 的偶数，每张不超过 16 MiB。每一格都需要角色，不能完全透明。
6. 在工坊选择「导入动作模板…」，选中包含三张图片的文件夹。预览后点击「保存并使用」。

槽位说明.png 只用于查看格位，不能导入为皮肤。小白喵喵参考图是姿势设计示例，应用通过姿势切换、旋转和位移生成动作，不是逐帧动画编辑器。

## 只准备一张图片

选择「导入 PNG…」。PNG 宽高各 32—2048 px，不超过 16 MiB。建议透明背景；白色背景不会自动被去掉。非正方形图片会等比适配。

单图使用通用轻摆、转向、点击反馈和上下滚轮抬落。单图不会自动生成抬爪、眨眼或睡觉等新造型。

## 管理

导入后可使用、改名、替换素材、删除和固定到首页。素材会复制进皮肤库；之后移动原图片或更新应用不会影响已保存的皮肤。
"""
try instructions.write(to: output.appendingPathComponent("使用说明.md"), atomically: true, encoding: .utf8)
