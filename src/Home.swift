import SwiftUI


enum Mode: String, CaseIterable {
    case quick = "快速扫描", full = "全盘扫描", custom = "自定义扫描"
    func title(_ lang:Language) -> String {
        switch self {
        case .quick: return lang(rawValue,"Quick Scan")
        case .full: return lang(rawValue,"Full Scan")
        case .custom: return lang(rawValue,"Custom Scan")
        }
    }
    func detail(_ lang:Language) -> String {
        switch self {
        case .quick: return lang("检查下载目录、启动项等常见位置","Downloads and startup items")
        case .full: return lang("扫描启动磁盘上可访问的文件","Scan files on your startup disk")
        case .custom: return lang("选择文件、文件夹或外接磁盘","Choose files, folders or drives")
        }
    }
    var symbol:String {
        switch self {
        case .quick: return "bolt.fill"
        case .full: return "internaldrive.fill"
        case .custom: return "folder.fill"
        }
    }
    var tint:Color {
        switch self {
        case .quick: return Color(0x06B595)
        case .full: return Color(0x398CF0)
        case .custom: return Color(0x8A74E4)
        }
    }
}
struct Choice:View {
    let lang:Language
    var mode:Mode
    var start:()->Void
    @State private var over = false
    var body: some View {
        Button(action:start) {
            HStack(spacing:18) {
                ZStack {
                    RoundedRectangle(cornerRadius:17,style:.continuous).fill(mode.tint.opacity(0.105))
                    Image(systemName:mode.symbol)
                        .font(.system(size:mode == .quick ? 28 : 25,weight:.medium))
                        .foregroundStyle(LinearGradient(colors:[mode.tint.opacity(0.72),mode.tint],startPoint:.top,endPoint:.bottom))
                }.frame(width:56,height:56)
                VStack(alignment:.leading,spacing:7) {
                    Text(mode.title(lang)).font(.system(size:19,weight:.semibold)).foregroundStyle(over ? mode.tint : .ink)
                    Text(mode.detail(lang)).font(.system(size:13)).lineLimit(1).minimumScaleFactor(0.92).foregroundStyle(Color.secondaryInk)
                }
                Spacer(minLength:0)
                Image(systemName:"chevron.right").font(.system(size:14,weight:.medium))
                    .foregroundStyle(over ? mode.tint : Color(0x94AAB4)).offset(x:over ? 3 : 0)
            }.padding(.horizontal,18).frame(width:360,height:98)
                .background(RoundedRectangle(cornerRadius:17).fill(over ? .white : .clear)
                    .shadow(color:mode.tint.opacity(over ? 0.13 : 0),radius:14,y:4))
                .contentShape(Rectangle())
        }.buttonStyle(.plain).onHover { over = $0 }.animation(.easeOut(duration:0.16),value:over)
    }
}
struct Home:View {
    let lang:Language
    var start:(Mode)->Void
    var body:some View {
        HStack(spacing:0) {
            VStack(spacing:4) {
                ForEach(Mode.allCases,id:\.self) { mode in
                    Choice(lang:lang,mode:mode) { start(mode) }
                    if mode != .custom { Color(0xE6EEF0).frame(width:266,height:1).offset(x:45) }
                }
            }.padding(.leading,38)
            Spacer()
            Cover().padding(.trailing,31)
        }
    }
}

struct Shell<Content: View>:View {
    @Binding var lang:Language
    let date:String
    @ViewBuilder var content:()->Content
    @State private var about = false
    var body:some View {
        ZStack {
            LinearGradient(colors:[.white,Color(0xFBFBFF),Color(0xF1F2FF)],startPoint:.leading,endPoint:.trailing)
            RadialGradient(colors:[Color(0xD9D1FF).opacity(0.82),Color(0xDFE7FF).opacity(0.34),.clear],center:UnitPoint(x:0.75,y:0.43),startRadius:20,endRadius:360)
            VStack(spacing:0) {
                HStack(spacing:6) {
                    Image(nsImage:Media.logoImage).resizable().interpolation(.high).frame(width:19,height:19)
                        .clipShape(RoundedRectangle(cornerRadius:5)).accessibilityHidden(true)
                    Text(lang.appName).font(.system(size:14,weight:.semibold)).foregroundStyle(Color.ink)
                }.frame(height:50)
                content().frame(maxWidth:.infinity,maxHeight:.infinity)
                VStack(spacing:0) {
                    Color(0xE1EDEF).frame(height:1)
                    HStack(spacing:8) {
                        Image(systemName:"cylinder.split.1x2")
                        Text(lang("病毒库日期","Database date")).fontWeight(.medium)
                        Text(date).monospacedDigit()
                        Spacer()
                        Image(systemName:"lock").foregroundStyle(Color.accent)
                        Text(lang("本地病毒库","Local database"))
                        Color(0xDAE7EB).frame(width:1,height:13).padding(.horizontal,6)
                        Button { lang = lang.other } label: {
                            HStack(spacing:5) {
                                Image(systemName:"globe").font(.system(size:13))
                                Text(lang.other.name).fontWeight(.medium)
                            }.foregroundStyle(Color.accent).frame(width:83,height:27)
                                .background(Capsule().fill(Color.accent.opacity(0.065)))
                                .overlay(Capsule().stroke(Color.accent.opacity(0.14)))
                                .contentShape(Capsule())
                        }.buttonStyle(.plain)
                            .help(lang("切换到英文","Switch to Chinese"))
                            .accessibilityLabel(lang("切换到英文 English","Switch to Chinese 中文"))
                        Color(0xDAE7EB).frame(width:1,height:13).padding(.horizontal,6)
                        Button { about.toggle() } label:{
                            Image(systemName:"info.circle").font(.system(size:15)).frame(width:22,height:24).contentShape(Rectangle())
                        }.buttonStyle(.plain).help(lang("关于银狼999扫描器","About Silver Wolf 999 Scanner")).accessibilityLabel(lang("关于银狼999扫描器","About Silver Wolf 999 Scanner"))
                            .popover(isPresented:$about,arrowEdge:.top) {
                                AboutView(lang:lang)
                            }
                    }.padding(.horizontal,28).frame(height:49).font(.system(size:12)).foregroundStyle(Color.secondaryInk)
                }.background(.white.opacity(0.52))
            }
        }.frame(width:840,height:502).preferredColorScheme(.light)
    }
}
