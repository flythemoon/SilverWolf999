import SwiftUI
import AppKit

extension Color {
    init(_ rgb:Int) {
        self.init(.sRGB, red:Double(rgb >> 16 & 255)/255, green:Double(rgb >> 8 & 255)/255, blue:Double(rgb & 255)/255, opacity:1)
    }
    static let ink = Color(0x202B43)
    static let secondaryInk = Color(0x5D697F)
    static let accent = Color(0x6552CB)
    static let safe = Color(0x008974)
}
enum Media:String, CaseIterable {
    case logo = "images (4).jpeg"
    case home = "silver-wolf-star-rail.gif"
    case detected = "honkai-star-rail-hsr.gif"
    case clean = "low-cortisol-hsr.gif"
    case closing = "silver-wolf-silver-wolf-99.gif"
    var fallback: String {
        switch self {
        case .home, .logo: return "shield.lefthalf.filled"
        case .clean: return "checkmark.shield"
        case .detected: return "exclamationmark.shield"
        case .closing: return "power"
        }
    }
    var url:URL {
        #if PREVIEW
        return URL(fileURLWithPath:FileManager.default.currentDirectoryPath).appendingPathComponent("assets").appendingPathComponent(rawValue)
        #else
        return Bundle.main.resourceURL!.appendingPathComponent("Media").appendingPathComponent(rawValue)
        #endif
    }
    static let logoImage = NSImage(contentsOf: Media.logo.url) ?? NSImage(systemSymbolName:"shield.lefthalf.filled",accessibilityDescription:nil) ?? NSImage()
}

// Let AppKit handle GIF frame delays, transparency and looping.
private struct GIFPlayer:NSViewRepresentable {
    let source:Media
    func makeNSView(context:Context) -> NSImageView {
        let view=NSImageView()
        view.imageScaling = .scaleAxesIndependently
        view.imageFrameStyle = .none
        view.canDrawSubviewsIntoLayer = true
        view.image = NSImage(contentsOf:source.url)
        view.animates = true
        view.setContentHuggingPriority(.defaultLow,for:.horizontal)
        view.setContentHuggingPriority(.defaultLow,for:.vertical)
        view.setContentCompressionResistancePriority(.defaultLow,for:.horizontal)
        view.setContentCompressionResistancePriority(.defaultLow,for:.vertical)
        return view
    }
    func updateNSView(_ view:NSImageView,context:Context) {}
    static func dismantleNSView(_ view:NSImageView,coordinator:()) {
        view.animates=false
        view.image=nil
    }
}
struct Clip:View {
    let source:Media
    let width:CGFloat
    let radius:CGFloat
    var body:some View {
        Group {
            if FileManager.default.fileExists(atPath:source.url.path) {
                GIFPlayer(source:source).id(source)
            } else {
                ZStack {
                    Color(0xF0EFFF)
                    Image(systemName:source.fallback).resizable().scaledToFit()
                        .foregroundStyle(Color.accent).padding(width * 0.2)
                }
            }
        }.frame(width:width,height:width * (source == .detected ? 215.0/374 : source == .clean ? 371.0/373 : 1))
            .clipShape(RoundedRectangle(cornerRadius:radius,style:.continuous))
            .allowsHitTesting(false).accessibilityHidden(true)
    }
}
struct Cover:View {
    var body:some View {
        ZStack {
            Clip(source:.home,width:296,radius:35)
                .padding(5)
                .background(RoundedRectangle(cornerRadius:40,style:.continuous).fill(.white.opacity(0.94)))
                .shadow(color:Color(0x5251AC).opacity(0.18),radius:22,y:9)
            Image(systemName:"sparkle").font(.system(size:20)).foregroundStyle(Color(0x9680ED)).offset(x:157,y:-144)
            Image(systemName:"sparkle").font(.system(size:12)).foregroundStyle(Color(0x7FBBF9)).offset(x:170,y:-158)
            Image(systemName:"sparkle").font(.system(size:16)).foregroundStyle(Color(0x9BA9F3)).offset(x:-161,y:128)
        }.frame(width:370,height:370).accessibilityHidden(true)
    }
}
