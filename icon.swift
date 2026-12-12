import AppKit

// Package the supplied JPEG at the standard macOS icon resolutions.
let image=NSImage(contentsOfFile:"assets/images (4).jpeg")!
var icons=Data()
func length(_ n:Int)->Data {
    var v=UInt32(n).bigEndian
    return withUnsafeBytes(of:&v){ Data($0) }
}
for (kind,pixels) in [("icp4",16),("ic11",32),("icp5",32),("ic12",64),("ic07",128),("ic13",256),("ic08",256),("ic14",512),("ic09",512),("ic10",1024)] {
    let size=CGFloat(pixels)
    let rep=NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:pixels,pixelsHigh:pixels,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current=NSGraphicsContext(bitmapImageRep:rep)!
    NSGraphicsContext.current?.imageInterpolation = .high
    let rect=NSRect(x:size*0.09,y:size*0.09,width:size*0.82,height:size*0.82)
    let path=NSBezierPath(roundedRect:rect,xRadius:size*0.18,yRadius:size*0.18)
    path.addClip()
    image.draw(in:rect,from:.zero,operation:.sourceOver,fraction:1)
    NSGraphicsContext.restoreGraphicsState()
    let png=rep.representation(using:.png,properties:[:])!
    icons.append(Data(kind.utf8)); icons.append(length(png.count+8)); icons.append(png)
}
try (Data("icns".utf8)+length(icons.count+8)+icons).write(to: URL(fileURLWithPath:"Wolf.icns"))
