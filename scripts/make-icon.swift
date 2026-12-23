// 앱 아이콘 PNG를 만든다. 사용법: swift scripts/make-icon.swift <폴더>.iconset

import Cocoa
for (n, px) in [("16x16",16),("16x16@2x",32),("32x32",32),("32x32@2x",64),("128x128",128),("128x128@2x",256),("256x256",256),("256x256@2x",512),("512x512",512),("512x512@2x",1024)] {
  let r = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
  NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: r); let s = CGFloat(px)
  let box = NSRect(x: s*0.09, y: s*0.09, width: s*0.82, height: s*0.82)
  NSGradient(starting: NSColor(srgbRed: 0.20, green: 0.48, blue: 0.96, alpha: 1), ending: NSColor(srgbRed: 0.10, green: 0.28, blue: 0.74, alpha: 1))!.draw(in: NSBezierPath(roundedRect: box, xRadius: s*0.185, yRadius: s*0.185), angle: -90)
  let t = NSAttributedString(string: "한A", attributes: [.font: NSFont.systemFont(ofSize: s*0.36, weight: .bold), .foregroundColor: NSColor.white]); let z = t.size()
  t.draw(at: NSPoint(x: (s - z.width)/2, y: (s - z.height)/2))
  try! r.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1] + "/icon_\(n).png"))
}
