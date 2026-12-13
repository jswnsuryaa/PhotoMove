#!/usr/bin/env swift

import AppKit

let outputPath = CommandLine.arguments.dropFirst().first ?? "icon.png"
let canvas = CGFloat(1024)
let image = NSImage(size: NSSize(width: canvas, height: canvas))
image.lockFocus()

guard let context = NSGraphicsContext.current?.cgContext else {
    fputs("Tidak bisa membuat graphics context\n", stderr)
    exit(1)
}

context.setAllowsAntialiasing(true)
context.setShouldAntialias(true)
NSColor.clear.setFill()
NSRect(x: 0, y: 0, width: canvas, height: canvas).fill()

let tileRect = NSRect(x: 70, y: 70, width: 884, height: 884)
let tilePath = NSBezierPath(roundedRect: tileRect, xRadius: 208, yRadius: 208)
let tileGradient = NSGradient(colors: [
    NSColor(calibratedRed: 0.10, green: 0.49, blue: 0.99, alpha: 1),
    NSColor(calibratedRed: 0.02, green: 0.28, blue: 0.76, alpha: 1),
])!

let shadow = NSShadow()
shadow.shadowColor = NSColor(calibratedWhite: 0.04, alpha: 0.30)
shadow.shadowBlurRadius = 28
shadow.shadowOffset = NSSize(width: 0, height: -12)
NSGraphicsContext.saveGraphicsState()
shadow.set()
tileGradient.draw(in: tilePath, angle: -55)
NSGraphicsContext.restoreGraphicsState()

context.saveGState()
tilePath.addClip()

let glow = NSBezierPath(ovalIn: NSRect(x: 360, y: 520, width: 760, height: 560))
NSColor.white.withAlphaComponent(0.13).setFill()
glow.fill()

let backCard = NSBezierPath(roundedRect: NSRect(x: 282, y: 242, width: 548, height: 440), xRadius: 68, yRadius: 68)
context.saveGState()
context.translateBy(x: 556, y: 462)
context.rotate(by: CGFloat(10 * Double.pi / 180))
context.translateBy(x: -556, y: -462)
NSColor.white.withAlphaComponent(0.38).setFill()
backCard.fill()
context.restoreGState()

let frontCardRect = NSRect(x: 180, y: 250, width: 590, height: 466)
let frontCard = NSBezierPath(roundedRect: frontCardRect, xRadius: 76, yRadius: 76)
context.saveGState()
context.translateBy(x: 475, y: 483)
context.rotate(by: CGFloat(-7 * Double.pi / 180))
context.translateBy(x: -475, y: -483)

let cardShadow = NSShadow()
cardShadow.shadowColor = NSColor(calibratedWhite: 0.02, alpha: 0.26)
cardShadow.shadowBlurRadius = 32
cardShadow.shadowOffset = NSSize(width: 0, height: -14)
NSGraphicsContext.saveGraphicsState()
cardShadow.set()
NSColor.white.setFill()
frontCard.fill()
NSGraphicsContext.restoreGraphicsState()

let photoRect = NSRect(x: 216, y: 286, width: 518, height: 392)
let photoPath = NSBezierPath(roundedRect: photoRect, xRadius: 48, yRadius: 48)
context.saveGState()
photoPath.addClip()
let photoGradient = NSGradient(colors: [
    NSColor(calibratedRed: 0.08, green: 0.80, blue: 0.70, alpha: 1),
    NSColor(calibratedRed: 0.10, green: 0.52, blue: 0.94, alpha: 1),
])!
photoGradient.draw(in: photoRect, angle: 60)

let sun = NSBezierPath(ovalIn: NSRect(x: 592, y: 546, width: 82, height: 82))
NSColor.white.withAlphaComponent(0.92).setFill()
sun.fill()

let backMountain = NSBezierPath()
backMountain.move(to: NSPoint(x: 216, y: 325))
backMountain.line(to: NSPoint(x: 402, y: 548))
backMountain.line(to: NSPoint(x: 574, y: 325))
backMountain.close()
NSColor(calibratedRed: 0.03, green: 0.54, blue: 0.63, alpha: 0.62).setFill()
backMountain.fill()

let frontMountain = NSBezierPath()
frontMountain.move(to: NSPoint(x: 382, y: 286))
frontMountain.line(to: NSPoint(x: 570, y: 500))
frontMountain.line(to: NSPoint(x: 734, y: 286))
frontMountain.close()
NSColor(calibratedRed: 0.02, green: 0.35, blue: 0.58, alpha: 0.60).setFill()
frontMountain.fill()
context.restoreGState()
context.restoreGState()

let badgeCenter = NSPoint(x: 770, y: 232)
let badgeRect = NSRect(x: badgeCenter.x - 112, y: badgeCenter.y - 112, width: 224, height: 224)
let badge = NSBezierPath(ovalIn: badgeRect)
let badgeShadow = NSShadow()
badgeShadow.shadowColor = NSColor(calibratedWhite: 0.01, alpha: 0.24)
badgeShadow.shadowBlurRadius = 20
badgeShadow.shadowOffset = NSSize(width: 0, height: -8)
NSGraphicsContext.saveGraphicsState()
badgeShadow.set()
NSColor.white.setFill()
badge.fill()
NSGraphicsContext.restoreGraphicsState()

let arrowColor = NSColor(calibratedRed: 0.03, green: 0.38, blue: 0.88, alpha: 1)
arrowColor.setStroke()
let shaft = NSBezierPath()
shaft.lineWidth = 29
shaft.lineCapStyle = .round
shaft.move(to: NSPoint(x: 714, y: 230))
shaft.line(to: NSPoint(x: 824, y: 230))
shaft.move(to: NSPoint(x: 786, y: 192))
shaft.line(to: NSPoint(x: 824, y: 230))
shaft.line(to: NSPoint(x: 786, y: 268))
shaft.stroke()

context.restoreGState()
image.unlockFocus()

guard let tiff = image.tiffRepresentation,
      let representation = NSBitmapImageRep(data: tiff),
      let png = representation.representation(using: .png, properties: [:]) else {
    fputs("Gagal membuat PNG\n", stderr)
    exit(1)
}

try png.write(to: URL(fileURLWithPath: outputPath), options: .atomic)
print("Ikon dibuat: \(outputPath)")
