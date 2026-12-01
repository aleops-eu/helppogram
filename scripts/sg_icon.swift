import AppKit
import CoreGraphics

enum Palette {
    case night
    case dawn

    var background: [CGColor] {
        switch self {
        case .night:
            return [rgb(0x070B24), rgb(0x16194A), rgb(0x34246E)]
        case .dawn:
            return [rgb(0x7FA8E8), rgb(0xF4A3B4), rgb(0xFFC27A)]
        }
    }

    var glow: CGColor {
        switch self {
        case .night:
            return rgb(0x8C7BFF, 0.35)
        case .dawn:
            return rgb(0xFFF1B8, 0.85)
        }
    }

    var feather: CGColor {
        switch self {
        case .night:
            return rgb(0xE9ECFF)
        case .dawn:
            return rgb(0xFFFFFF)
        }
    }

    var featherEdge: CGColor {
        switch self {
        case .night:
            return rgb(0x9FA8E8, 0.9)
        case .dawn:
            return rgb(0xE8A08A, 0.75)
        }
    }

    var planeLight: CGColor {
        return rgb(0xFFFFFF)
    }

    var planeShade: CGColor {
        switch self {
        case .night:
            return rgb(0xB9C1F2)
        case .dawn:
            return rgb(0xF3C9C0)
        }
    }

    var shadow: CGColor {
        switch self {
        case .night:
            return rgb(0x000000, 0.45)
        case .dawn:
            return rgb(0x8A3A3A, 0.28)
        }
    }
}

func rgb(_ hex: UInt32, _ alpha: CGFloat = 1.0) -> CGColor {
    let r = CGFloat((hex >> 16) & 0xFF) / 255.0
    let g = CGFloat((hex >> 8) & 0xFF) / 255.0
    let b = CGFloat(hex & 0xFF) / 255.0
    return CGColor(srgbRed: r, green: g, blue: b, alpha: alpha)
}

struct Generator {
    var seed: UInt64 = 0x5EED1234

    mutating func next() -> CGFloat {
        seed = seed &* 6364136223846793005 &+ 1442695040888963407
        return CGFloat((seed >> 33) & 0xFFFFFF) / CGFloat(0xFFFFFF)
    }
}

func makeContext(_ size: Int) -> CGContext {
    let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    ctx.setShouldAntialias(true)
    ctx.interpolationQuality = .high
    let scale = CGFloat(size) / 1024.0
    ctx.scaleBy(x: scale, y: scale)
    return ctx
}

func drawBackground(_ ctx: CGContext, _ palette: Palette, in rect: CGRect) {
    let gradient = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB), colors: palette.background as CFArray, locations: [0, 0.55, 1])!
    switch palette {
    case .night:
        ctx.drawLinearGradient(gradient, start: CGPoint(x: rect.midX, y: rect.maxY), end: CGPoint(x: rect.midX, y: rect.minY), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    case .dawn:
        ctx.drawLinearGradient(gradient, start: CGPoint(x: rect.midX, y: rect.maxY), end: CGPoint(x: rect.midX, y: rect.minY), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    }

    let glowCenter: CGPoint
    let glowRadius: CGFloat
    switch palette {
    case .night:
        glowCenter = CGPoint(x: rect.midX + rect.width * 0.18, y: rect.midY + rect.height * 0.05)
        glowRadius = rect.width * 0.55
    case .dawn:
        glowCenter = CGPoint(x: rect.midX, y: rect.minY - rect.height * 0.02)
        glowRadius = rect.width * 0.75
    }
    let glow = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB), colors: [palette.glow, palette.glow.copy(alpha: 0)!] as CFArray, locations: [0, 1])!
    ctx.drawRadialGradient(glow, startCenter: glowCenter, startRadius: 0, endCenter: glowCenter, endRadius: glowRadius, options: [])

    switch palette {
    case .night:
        var gen = Generator()
        for _ in 0 ..< 70 {
            let x = rect.minX + gen.next() * rect.width
            let y = rect.minY + rect.height * 0.25 + gen.next() * rect.height * 0.75
            let r = 1.6 + gen.next() * gen.next() * 5.0
            let a = 0.35 + gen.next() * 0.65
            ctx.setFillColor(rgb(0xFFFFFF, a))
            ctx.fillEllipse(in: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2))
        }
        for star in [CGPoint(x: 0.22, y: 0.80), CGPoint(x: 0.80, y: 0.86), CGPoint(x: 0.70, y: 0.30)] {
            sparkle(ctx, center: CGPoint(x: rect.minX + rect.width * star.x, y: rect.minY + rect.height * star.y), size: 22)
        }
    case .dawn:
        let sun = CGPoint(x: rect.midX, y: rect.minY + rect.height * 0.02)
        ctx.setFillColor(rgb(0xFFF4D6, 0.9))
        ctx.fillEllipse(in: CGRect(x: sun.x - 150, y: sun.y - 150, width: 300, height: 300))
        drawCloud(ctx, at: CGPoint(x: rect.minX + rect.width * 0.18, y: rect.minY + rect.height * 0.22), scale: 1.0)
        drawCloud(ctx, at: CGPoint(x: rect.minX + rect.width * 0.84, y: rect.minY + rect.height * 0.14), scale: 0.8)
    }
}

func sparkle(_ ctx: CGContext, center: CGPoint, size: CGFloat) {
    let path = CGMutablePath()
    let s = size
    let w = size * 0.22
    path.move(to: CGPoint(x: center.x, y: center.y + s))
    path.addQuadCurve(to: CGPoint(x: center.x + s, y: center.y), control: CGPoint(x: center.x + w, y: center.y + w))
    path.addQuadCurve(to: CGPoint(x: center.x, y: center.y - s), control: CGPoint(x: center.x + w, y: center.y - w))
    path.addQuadCurve(to: CGPoint(x: center.x - s, y: center.y), control: CGPoint(x: center.x - w, y: center.y - w))
    path.addQuadCurve(to: CGPoint(x: center.x, y: center.y + s), control: CGPoint(x: center.x - w, y: center.y + w))
    ctx.setFillColor(rgb(0xFFFFFF, 0.95))
    ctx.addPath(path)
    ctx.fillPath()
}

func drawCloud(_ ctx: CGContext, at p: CGPoint, scale: CGFloat) {
    ctx.setFillColor(rgb(0xFFFFFF, 0.55))
    let blobs: [(CGFloat, CGFloat, CGFloat)] = [(-70, 0, 46), (-20, 22, 62), (40, 10, 52), (85, -4, 38)]
    for (dx, dy, r) in blobs {
        let rr = r * scale
        ctx.fillEllipse(in: CGRect(x: p.x + dx * scale - rr, y: p.y + dy * scale - rr, width: rr * 2, height: rr * 2))
    }
    ctx.fill(CGRect(x: p.x - 110 * scale, y: p.y - 38 * scale, width: 230 * scale, height: 38 * scale))
}

func featherPath(base: CGPoint, angle: CGFloat, length: CGFloat, width: CGFloat) -> CGPath {
    let path = CGMutablePath()
    let dx = cos(angle)
    let dy = sin(angle)
    let nx = -dy
    let ny = dx
    let tip = CGPoint(x: base.x + dx * length, y: base.y + dy * length)
    let half = width / 2
    let b1 = CGPoint(x: base.x + nx * half * 0.55, y: base.y + ny * half * 0.55)
    let b2 = CGPoint(x: base.x - nx * half * 0.55, y: base.y - ny * half * 0.55)
    let m = 0.62
    let c1 = CGPoint(x: base.x + dx * length * m + nx * half, y: base.y + dy * length * m + ny * half)
    let c2 = CGPoint(x: base.x + dx * length * m - nx * half, y: base.y + dy * length * m - ny * half)
    let tipRound = CGPoint(x: tip.x - dx * width * 0.12, y: tip.y - dy * width * 0.12)
    path.move(to: b1)
    path.addQuadCurve(to: CGPoint(x: tipRound.x + nx * half * 0.55, y: tipRound.y + ny * half * 0.55), control: c1)
    path.addQuadCurve(to: CGPoint(x: tipRound.x - nx * half * 0.55, y: tipRound.y - ny * half * 0.55), control: CGPoint(x: tip.x + dx * width * 0.25, y: tip.y + dy * width * 0.25))
    path.addQuadCurve(to: b2, control: c2)
    path.closeSubpath()
    return path
}

func quadPoint(_ a: CGPoint, _ c: CGPoint, _ b: CGPoint, _ t: CGFloat) -> CGPoint {
    let u = 1 - t
    return CGPoint(x: u * u * a.x + 2 * u * t * c.x + t * t * b.x, y: u * u * a.y + 2 * u * t * c.y + t * t * b.y)
}

func drawWingRow(_ ctx: CGContext, _ palette: Palette, bone: (CGPoint, CGPoint, CGPoint), range: ClosedRange<CGFloat>, count: Int, angles: (CGFloat, CGFloat), lengths: (CGFloat, CGFloat), width: CGFloat) {
    for i in (0 ..< count).reversed() {
        let t = CGFloat(i) / CGFloat(max(1, count - 1))
        let bt = range.lowerBound + (range.upperBound - range.lowerBound) * t
        let base = quadPoint(bone.0, bone.1, bone.2, bt)
        let angle = angles.0 + (angles.1 - angles.0) * t
        let length = lengths.0 + (lengths.1 - lengths.0) * pow(t, 1.3)
        let path = featherPath(base: base, angle: angle, length: length, width: width)
        ctx.addPath(path)
        ctx.setFillColor(palette.feather)
        ctx.fillPath()
        ctx.addPath(path)
        ctx.setStrokeColor(palette.featherEdge)
        ctx.setLineWidth(4.5)
        ctx.strokePath()
    }
}

func lerp(_ a: CGPoint, _ b: CGPoint, _ t: CGFloat) -> CGPoint {
    return CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
}

func wingPath(shoulder: CGPoint, lead: CGPoint, tip: CGPoint, trailControl: CGPoint, back: CGPoint, lobes: Int, notchDepth: CGFloat, bulge: CGFloat) -> CGPath {
    let path = CGMutablePath()
    path.move(to: shoulder)
    path.addQuadCurve(to: tip, control: lead)
    var tips: [CGPoint] = []
    for i in 0 ... lobes {
        tips.append(quadPoint(tip, trailControl, back, CGFloat(i) / CGFloat(lobes)))
    }
    var previous = tips[0]
    for i in 1 ... lobes {
        let next = tips[i]
        let mid = lerp(previous, next, 0.5)
        let inward = lerp(mid, shoulder, notchDepth)
        let notch = i == lobes ? next : inward
        let d = CGPoint(x: notch.x - previous.x, y: notch.y - previous.y)
        let len = max(1, hypot(d.x, d.y))
        let n = CGPoint(x: d.y / len, y: -d.x / len)
        let c1 = CGPoint(x: previous.x + n.x * bulge, y: previous.y + n.y * bulge)
        let c2 = CGPoint(x: notch.x + n.x * bulge * 0.4, y: notch.y + n.y * bulge * 0.4)
        path.addCurve(to: notch, control1: c1, control2: c2)
        if i < lobes {
            path.addLine(to: tips[i])
        }
        previous = tips[i]
    }
    path.addQuadCurve(to: shoulder, control: lerp(back, shoulder, 0.5))
    path.closeSubpath()
    return path
}

func drawWing(_ ctx: CGContext, _ palette: Palette) {
    let primary = wingPath(shoulder: CGPoint(x: 560, y: 470), lead: CGPoint(x: 470, y: 830), tip: CGPoint(x: 150, y: 870), trailControl: CGPoint(x: 150, y: 600), back: CGPoint(x: 360, y: 450), lobes: 5, notchDepth: 0.18, bulge: 38)
    ctx.addPath(primary)
    ctx.setFillColor(palette.feather)
    ctx.fillPath()
    ctx.addPath(primary)
    ctx.setStrokeColor(palette.featherEdge)
    ctx.setLineWidth(6)
    ctx.setLineJoin(.round)
    ctx.strokePath()

    let covert = wingPath(shoulder: CGPoint(x: 560, y: 470), lead: CGPoint(x: 500, y: 760), tip: CGPoint(x: 300, y: 790), trailControl: CGPoint(x: 290, y: 600), back: CGPoint(x: 420, y: 480), lobes: 4, notchDepth: 0.16, bulge: 30)
    ctx.addPath(covert)
    ctx.setFillColor(palette.feather)
    ctx.fillPath()
    ctx.addPath(covert)
    ctx.setStrokeColor(palette.featherEdge)
    ctx.setLineWidth(5)
    ctx.strokePath()

    let inner = wingPath(shoulder: CGPoint(x: 560, y: 470), lead: CGPoint(x: 530, y: 680), tip: CGPoint(x: 420, y: 700), trailControl: CGPoint(x: 410, y: 580), back: CGPoint(x: 470, y: 490), lobes: 3, notchDepth: 0.14, bulge: 22)
    ctx.addPath(inner)
    ctx.setFillColor(palette.feather)
    ctx.fillPath()
    ctx.addPath(inner)
    ctx.setStrokeColor(palette.featherEdge)
    ctx.setLineWidth(4.5)
    ctx.strokePath()
}

func drawPlane(_ ctx: CGContext, _ palette: Palette) {
    let nose = CGPoint(x: 860, y: 600)
    let tail = CGPoint(x: 170, y: 430)
    let keel = CGPoint(x: 470, y: 210)
    let fold = CGPoint(x: 440, y: 390)
    let flap = CGPoint(x: 400, y: 290)

    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -14), blur: 34, color: palette.shadow)
    drawWing(ctx, palette)

    let body = CGMutablePath()
    body.move(to: tail)
    body.addLine(to: nose)
    body.addLine(to: keel)
    body.closeSubpath()
    ctx.addPath(body)
    ctx.setFillColor(palette.planeLight)
    ctx.fillPath()
    ctx.restoreGState()

    let shade = CGMutablePath()
    shade.move(to: fold)
    shade.addLine(to: nose)
    shade.addLine(to: keel)
    shade.closeSubpath()
    ctx.addPath(shade)
    ctx.setFillColor(palette.planeShade)
    ctx.fillPath()

    let tuck = CGMutablePath()
    tuck.move(to: fold)
    tuck.addLine(to: keel)
    tuck.addLine(to: flap)
    tuck.closeSubpath()
    ctx.addPath(tuck)
    ctx.setFillColor(palette.planeShade.copy(alpha: 0.75)!)
    ctx.fillPath()
}

func renderFull(_ palette: Palette, size: Int, squircle: Bool) -> CGImage {
    let ctx = makeContext(size)
    let canvas = CGRect(x: 0, y: 0, width: 1024, height: 1024)
    let rect = squircle ? canvas.insetBy(dx: 100, dy: 100) : canvas
    if squircle {
        let shape = CGPath(roundedRect: rect, cornerWidth: 185, cornerHeight: 185, transform: nil)
        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width: 0, height: -10), blur: 24, color: rgb(0x000000, 0.35))
        ctx.addPath(shape)
        ctx.setFillColor(palette.background[1])
        ctx.fillPath()
        ctx.restoreGState()
        ctx.addPath(shape)
        ctx.clip()
    }
    drawBackground(ctx, palette, in: rect)
    if squircle {
        ctx.translateBy(x: rect.minX, y: rect.minY)
        ctx.scaleBy(x: rect.width / 1024, y: rect.height / 1024)
    }
    drawPlane(ctx, palette)
    return ctx.makeImage()!
}

func renderForeground(_ palette: Palette) -> CGImage {
    let ctx = makeContext(1024)
    drawPlane(ctx, palette)
    return ctx.makeImage()!
}

func renderBackground(_ palette: Palette) -> CGImage {
    let ctx = makeContext(1024)
    drawBackground(ctx, palette, in: CGRect(x: 0, y: 0, width: 1024, height: 1024))
    return ctx.makeImage()!
}

func writePNG(_ image: CGImage, _ path: String) {
    let rep = NSBitmapImageRep(cgImage: image)
    try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: path))
}

let args = CommandLine.arguments
let root = args.count > 1 ? args[1] : FileManager.default.currentDirectoryPath
let fm = FileManager.default

let appiconset = root + "/Telegram-Mac/Assets.xcassets/AppIcon.appiconset"
let sizes: [(String, Int)] = [
    ("Logo_16.png", 16), ("Logo_32.png", 32), ("Logo_32-1.png", 32), ("Logo_64.png", 64),
    ("Logo_128.png", 128), ("Logo_256.png", 256), ("Logo_256-1.png", 256), ("Logo_512.png", 512),
    ("Logo_512-1.png", 512), ("Logo_1024.png", 1024),
]
for (name, size) in sizes {
    writePNG(renderFull(.dawn, size: size, squircle: true), appiconset + "/" + name)
}

let iconAssets = root + "/Telegram-Mac/AppIcon.icon/Assets"
try? fm.removeItem(atPath: iconAssets)
try! fm.createDirectory(atPath: iconAssets, withIntermediateDirectories: true)
writePNG(renderBackground(.dawn), iconAssets + "/SkyDawn.png")
writePNG(renderBackground(.night), iconAssets + "/SkyNight.png")
writePNG(renderForeground(.dawn), iconAssets + "/PlaneDawn.png")
writePNG(renderForeground(.night), iconAssets + "/PlaneNight.png")

for (name, palette) in [("DockIconDawn", Palette.dawn), ("DockIconNight", Palette.night)] {
    let dir = root + "/Telegram-Mac/Assets.xcassets/\(name).imageset"
    try! fm.createDirectory(atPath: dir, withIntermediateDirectories: true)
    writePNG(renderFull(palette, size: 1024, squircle: true), dir + "/\(name).png")
    let contents = """
    {
      "images" : [
        {
          "filename" : "\(name).png",
          "idiom" : "universal"
        }
      ],
      "info" : {
        "author" : "xcode",
        "version" : 1
      }
    }

    """
    try! contents.write(toFile: dir + "/Contents.json", atomically: true, encoding: .utf8)
}

if args.count > 2 {
    let preview = makeContext(1024)
    let dawn = renderFull(.dawn, size: 512, squircle: true)
    let night = renderFull(.night, size: 512, squircle: true)
    preview.setFillColor(rgb(0x808080))
    preview.fill(CGRect(x: 0, y: 0, width: 1024, height: 1024))
    preview.draw(dawn, in: CGRect(x: 0, y: 256, width: 512, height: 512))
    preview.draw(night, in: CGRect(x: 512, y: 256, width: 512, height: 512))
    writePNG(preview.makeImage()!, args[2])
}
