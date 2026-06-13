import Cocoa

/// 生成应用图标：仪表盘风格
let sizes = [16, 32, 64, 128, 256, 512]
let iconsetDir = "/tmp/AppIcon.iconset"
let fm = FileManager.default
try? fm.createDirectory(atPath: iconsetDir, withIntermediateDirectories: true)

func renderIcon(size: Int, scale: Int) -> NSImage {
    let dim = CGFloat(size * scale)
    let image = NSImage(size: NSSize(width: dim, height: dim))

    image.lockFocus()
    defer { image.unlockFocus() }

    // 背景圆角矩形
    let bgPath = NSBezierPath(roundedRect: NSRect(x: dim*0.05, y: dim*0.05, width: dim*0.9, height: dim*0.9),
                              xRadius: dim*0.18, yRadius: dim*0.18)
    NSColor(red: 0.15, green: 0.15, blue: 0.17, alpha: 1.0).setFill()
    bgPath.fill()

    // 环形仪表
    let center = NSPoint(x: dim/2, y: dim/2)
    let radius = dim * 0.32
    let lineW = dim * 0.13

    // 背景环
    let bgRing = NSBezierPath()
    bgRing.appendArc(withCenter: center, radius: radius,
                     startAngle: 135, endAngle: 405)
    bgRing.lineWidth = lineW
    bgRing.lineCapStyle = .round
    NSColor.white.withAlphaComponent(0.15).setStroke()
    bgRing.stroke()

    // 绿色段 (0-50%)
    let greenArc = NSBezierPath()
    greenArc.appendArc(withCenter: center, radius: radius,
                       startAngle: 135, endAngle: 270)
    greenArc.lineWidth = lineW
    greenArc.lineCapStyle = .round
    NSColor(red: 0.2, green: 0.8, blue: 0.4, alpha: 1.0).setStroke()
    greenArc.stroke()

    // 橙色段 (50-80%)
    let orangeArc = NSBezierPath()
    orangeArc.appendArc(withCenter: center, radius: radius,
                        startAngle: 270, endAngle: 360)
    orangeArc.lineWidth = lineW
    orangeArc.lineCapStyle = .round
    NSColor(red: 1.0, green: 0.65, blue: 0.1, alpha: 1.0).setStroke()
    orangeArc.stroke()

    // 红色段 (80-100%)
    let redArc = NSBezierPath()
    redArc.appendArc(withCenter: center, radius: radius,
                     startAngle: 360, endAngle: 405)
    redArc.lineWidth = lineW
    redArc.lineCapStyle = .round
    NSColor(red: 0.95, green: 0.25, blue: 0.25, alpha: 1.0).setStroke()
    redArc.stroke()

    // 指针
    let needle = NSBezierPath()
    let needleAngle: CGFloat = 225 // 指针角度（指向 ~50% 位置）
    let needleLen = radius * 0.7
    let tipX = center.x + cos(needleAngle * .pi / 180) * needleLen
    let tipY = center.y + sin(needleAngle * .pi / 180) * needleLen
    needle.move(to: center)
    needle.line(to: NSPoint(x: tipX, y: tipY))
    needle.lineWidth = dim * 0.04
    needle.lineCapStyle = .round
    NSColor.white.setStroke()
    needle.stroke()

    // 圆心
    let dot = NSBezierPath(ovalIn: NSRect(x: center.x - dim*0.04, y: center.y - dim*0.04,
                                          width: dim*0.08, height: dim*0.08))
    NSColor.white.setFill()
    dot.fill()

    return image
}

// 渲染
for size in sizes {
    let scale2x = renderIcon(size: size, scale: 2)
    let scale1x = renderIcon(size: size, scale: 1)

    // 写入 @2x
    if let tiff = scale2x.tiffRepresentation,
       let bitmap = NSBitmapImageRep(data: tiff),
       let png = bitmap.representation(using: .png, properties: [:]) {
        let name = size >= 64 ? "icon_\(size)x\(size)@2x.png" : "icon_\(size)x\(size)@2x.png"
        try png.write(to: URL(fileURLWithPath: "\(iconsetDir)/\(name)"))
    }

    // 写入 @1x
    if let tiff = scale1x.tiffRepresentation,
       let bitmap = NSBitmapImageRep(data: tiff),
       let png = bitmap.representation(using: .png, properties: [:]) {
        let name = "icon_\(size)x\(size).png"
        try png.write(to: URL(fileURLWithPath: "\(iconsetDir)/\(name)"))
    }

    print("  ✓ \(size)x\(size)")
}

print("✅ Icons rendered in \(iconsetDir)")
