import SwiftUI

struct ExitPrompt:View {
    @ObservedObject var session:Session
    var lang:Language { session.lang }
    var body:some View {
        ZStack {
            Color(0x18213F).opacity(0.28).ignoresSafeArea().contentShape(Rectangle()).onTapGesture {}
            VStack(spacing:18) {
                Clip(source:.closing,width:176,radius:22)
                Text(lang("你确定要关闭吗？","Are you sure you want to quit?"))
                    .font(.system(size:17,weight:.semibold)).foregroundStyle(Color.ink)
                HStack(spacing:12) {
                    Button {
                        session.confirmClose=false
                        session.quitting=true
                        NSApp.terminate(nil)
                    } label:{
                        Text(lang("关闭","Quit")).frame(width:118,height:36)
                            .background(RoundedRectangle(cornerRadius:10).fill(Color.accent))
                            .foregroundStyle(.white)
                    }.buttonStyle(.plain)
                    Button { session.confirmClose=false } label:{
                        Text(lang("取消","Cancel")).frame(width:118,height:36)
                            .background(RoundedRectangle(cornerRadius:10).fill(Color(0xF0EFFA)))
                            .foregroundStyle(Color.ink)
                    }.buttonStyle(.plain).keyboardShortcut(.cancelAction)
                }.font(.system(size:14,weight:.medium))
            }.padding(24).background(RoundedRectangle(cornerRadius:25,style:.continuous).fill(.white))
                .shadow(color:Color(0x1D1546).opacity(0.18),radius:22,y:10)
        }.accessibilityElement(children:.contain).accessibilityAddTraits(.isModal)
    }
}
