// Run with swift tool/generate_icons.swift from the project root on macOS.
import CoreGraphics
import Foundation
import ImageIO

let android = "android/app/src/main/res"
let ios = "ios/Runner/Assets.xcassets"

func color(_ rgb: Int) -> CGColor {
    CGColor(srgbRed: CGFloat((rgb >> 16) & 255) / 255,
            green: CGFloat((rgb >> 8) & 255) / 255,
            blue: CGFloat(rgb & 255) / 255, alpha: 1)
}

func draw(_ path: String, pixels: Int, span: CGFloat, background: Bool = false, mono: Bool = false) throws {
    let target = URL(fileURLWithPath: path)
    try FileManager.default.createDirectory(at: target.deletingLastPathComponent(), withIntermediateDirectories: true)
    let alpha: CGImageAlphaInfo = background ? .noneSkipLast : .premultipliedLast
    let ctx = CGContext(data: nil, width: pixels, height: pixels, bitsPerComponent: 8,
                        bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: alpha.rawValue)!
    let side = CGFloat(pixels)
    ctx.translateBy(x: side / 2, y: side / 2)
    ctx.scaleBy(x: side / span, y: -side / span)
    if background {
        ctx.setFillColor(color(0x6B2FE6))
        ctx.fill(CGRect(x: -span/2, y: -span/2, width: span, height: span))
    }
    if !mono {
        ctx.saveGState()
        ctx.rotate(by: -0.16)
        ctx.setFillColor(color(0xF7B4EF))
        ctx.addPath(CGPath(roundedRect: CGRect(x: -26, y: -26, width: 48, height: 48),
                           cornerWidth: 7, cornerHeight: 7, transform: nil))
        ctx.fillPath()
        ctx.restoreGState()
    }
    ctx.rotate(by: 0.065)
    ctx.translateBy(x: 2, y: 2)
    ctx.setFillColor(color(0xFCE5A2))
    ctx.move(to: CGPoint(x: -17, y: -24))
    ctx.addLine(to: CGPoint(x: 17, y: -24))
    ctx.addQuadCurve(to: CGPoint(x: 24, y: -17), control: CGPoint(x: 24, y: -24))
    ctx.addLine(to: CGPoint(x: 24, y: 10))
    ctx.addLine(to: CGPoint(x: 10, y: 24))
    ctx.addLine(to: CGPoint(x: -17, y: 24))
    ctx.addQuadCurve(to: CGPoint(x: -24, y: 17), control: CGPoint(x: -24, y: 24))
    ctx.addLine(to: CGPoint(x: -24, y: -17))
    ctx.addQuadCurve(to: CGPoint(x: -17, y: -24), control: CGPoint(x: -24, y: -24))
    ctx.fillPath()
    if mono { ctx.setBlendMode(.clear) }
    ctx.setFillColor(color(0xE8B400))
    ctx.move(to: CGPoint(x: 10, y: 24))
    ctx.addLine(to: CGPoint(x: 10, y: 14))
    ctx.addQuadCurve(to: CGPoint(x: 14, y: 10), control: CGPoint(x: 10, y: 10))
    ctx.addLine(to: CGPoint(x: 24, y: 10))
    ctx.fillPath()
    ctx.setFillColor(color(0x111113))
    for x in [-8, 6] {
        ctx.fillEllipse(in: CGRect(x: CGFloat(x) - 2.3, y: -9, width: 4.6, height: 6.4))
    }
    ctx.setStrokeColor(color(0x111113))
    ctx.setLineWidth(3.6)
    ctx.setLineCap(.round)
    ctx.move(to: CGPoint(x: -10, y: 3))
    ctx.addCurve(to: CGPoint(x: 8, y: 3), control1: CGPoint(x: -6, y: 10), control2: CGPoint(x: 4, y: 10))
    ctx.strokePath()
    let file = CGImageDestinationCreateWithURL(target as CFURL, "public.png" as CFString, 1, nil)!
    CGImageDestinationAddImage(file, ctx.makeImage()!, nil)
    precondition(CGImageDestinationFinalize(file))
}

for (density, unit) in [("mdpi", 2), ("hdpi", 3), ("xhdpi", 4), ("xxhdpi", 6), ("xxxhdpi", 8)] {
    let root = "\(android)/mipmap-\(density)"
    try draw("\(root)/ic_launcher.png", pixels: 24 * unit, span: 76, background: true)
    try draw("\(root)/ic_note.png", pixels: 54 * unit, span: 114)
    try draw("\(root)/ic_mono.png", pixels: 54 * unit, span: 114, mono: true)
    try draw("\(android)/drawable-\(density)/launch_note.png", pixels: 144 * unit, span: 144)
}
let catalog = "\(ios)/AppIcon.appiconset"
let names = try FileManager.default.contentsOfDirectory(atPath: catalog)
for name in names where name.hasPrefix("Icon-App-") && name.hasSuffix(".png") {
    let size = Double(name.dropFirst(9).prefix(while: { $0 != "x" }))!
    let scale = Double(name.split(separator: "@").last!.prefix(1))!
    try draw("\(catalog)/\(name)", pixels: Int(size * scale), span: 76, background: true)
}
for scale in 1...3 {
    let suffix = scale == 1 ? "" : "@\(scale)x"
    try draw("\(ios)/LaunchImage.imageset/LaunchImage\(suffix).png", pixels: 144 * scale, span: 72)
}
