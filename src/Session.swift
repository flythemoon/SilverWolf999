import SwiftUI

@MainActor
final class Session:ObservableObject {
    @Published var lang = Language.initial {
        didSet { languageChanged?(lang) }
    }
    var languageChanged: ((Language) -> Void)?
    @Published var mode:Mode?
    @Published var report=Report()
    @Published var cancelling=false
    @Published var confirmClose=false
    weak var window:NSWindow?
    var job:ScanJob?
    var quitting=false
    let date=ScanJob.date
    func choose(_ selection:Mode) {
        guard mode==nil,job==nil else { return }
        switch selection {
        case .quick:
            let home=FileManager.default.homeDirectoryForCurrentUser.path
            var dirs=[home+"/Downloads",home+"/Library/LaunchAgents","/Library/LaunchAgents","/Library/LaunchDaemons","/Library/StartupItems",home+"/Library/StartupItems"]
            dirs.removeAll { p in var s=stat(); return lstat(p,&s) != 0 && errno==ENOENT }
            start(selection,dirs)
        case .full: start(selection,["/"])
        case .custom:
            let panel=NSOpenPanel()
            panel.canChooseFiles=true
            panel.canChooseDirectories=true
            panel.allowsMultipleSelection=true
            panel.resolvesAliases=false
            panel.prompt=lang("开始扫描","Start Scan")
            panel.title=lang("选择要扫描的文件或文件夹","Choose files or folders to scan")
            guard let window=window, window.attachedSheet==nil else { return }
            panel.beginSheetModal(for:window) { answer in
                if answer == .OK { self.start(.custom,panel.urls.map{$0.path}) }
            }
        }
    }
    func start(_ selected:Mode,_ paths:[String]) {
        guard mode==nil,job==nil,!quitting else { return }
        let work=ScanJob()
        job=work
        report=Report()
        mode=selected
        DispatchQueue.global(qos:.utility).async {
            work.run(selected,paths) { snapshot in
                DispatchQueue.main.async {
                    self.report=snapshot
                    if snapshot.finished {
                        self.job=nil
                        self.cancelling=false
                        if self.quitting { NSApp.reply(toApplicationShouldTerminate:true) }
                    }
                }
            }
        }
    }
    func stop() { if let job { cancelling=true; job.cancel() } }
    func reset() { if job==nil { mode=nil; report=Report() } }
}

struct ReportView:View {
    @ObservedObject var session:Session
    @State private var showSkipped=false
    var lang:Language { session.lang }
    var r:Report { session.report }
    @State private var missingFolder=false
    private func reveal(_ path:String) {
        let file=URL(fileURLWithPath:path)
        let parent=file.deletingLastPathComponent()
        var directory:ObjCBool = false
        guard FileManager.default.fileExists(atPath:parent.path,isDirectory:&directory), directory.boolValue else {
            missingFolder=true
            return
        }
        if FileManager.default.fileExists(atPath:path) {
            NSWorkspace.shared.activateFileViewerSelecting([file])
        } else if !NSWorkspace.shared.selectFile(nil,inFileViewerRootedAtPath:parent.path) {
            missingFolder=true
        }
    }
    var alert:Bool { !r.threats.isEmpty || r.failure != nil }
    var color:Color { alert ? Color(0xC75341) : .accent }
    var title:String {
        if session.cancelling { return lang("正在停止扫描…","Stopping scan…") }
        if !r.finished { return r.message.text(lang) }
        if r.failure != nil { return lang("扫描未完成","Scan incomplete") }
        if r.stopped { return lang("已停止扫描","Scan stopped") }
        if !r.threats.isEmpty { return lang("发现 \(r.threats.count) 个威胁", r.threats.count == 1 ? "1 suspicious file found" : "\(r.threats.count) suspicious files found") }
        if r.checked==0 { return lang("没有可扫描的文件","No files to scan") }
        return lang("已扫描文件中未发现威胁","No threats found in scanned files")
    }
    var detail:String {
        if let failure=r.failure { return failure.text(lang) }
        if !r.finished { return r.current.isEmpty ? lang("请稍候","Please wait") : r.current }
        if !r.threats.isEmpty { return lang("本次扫描未采取任何行动，若要采取行动，请前往对应文件夹删除文件。","No action was taken. To remove a file, open its folder and delete it in Finder.") }
        if r.stopped { return lang("仅显示停止前的扫描结果。","Only results from before the scan stopped are shown.") }
        if r.skipped>0 { return lang("部分项目未能完整扫描，可在下方查看原因。","Some items could not be fully scanned. See details below.") }
        return ""
    }
    func time(_ now:Date)->String {
        let sec=max(0,Int((r.end ?? now).timeIntervalSince(r.start)))
        return String(format:"%02d:%02d:%02d",sec/3600,sec/60%60,sec%60)
    }
    var body:some View {
        VStack(alignment:.leading,spacing:16) {
            HStack(spacing:18) {
                let showVerdict = r.finished && !r.stopped && r.failure == nil && r.checked > 0
                if showVerdict {
                    Clip(source:alert ? .detected : .clean,width:alert ? 136 : 80,radius:14)
                        .shadow(color:Color.ink.opacity(0.09),radius:6,y:3)
                } else {
                    ZStack {
                        Circle().fill(color.opacity(0.09))
                        if !r.finished { ProgressView().controlSize(.regular) }
                        else { Image(systemName:alert ? "exclamationmark.shield.fill" : "minus.circle")
                            .font(.system(size:32)).foregroundStyle(color) }
                    }.frame(width:63,height:63)
                }
                VStack(alignment:.leading,spacing:7) {
                    Text(session.mode?.title(lang) ?? "").foregroundStyle(Color.secondaryInk).font(.system(size:13))
                    HStack(spacing:9) {
                        Text(title).font(.system(size:23,weight:.semibold)).foregroundStyle(Color.ink)
                            .lineLimit(1).minimumScaleFactor(0.78)
                        if showVerdict {
                            Image(systemName:alert ? "exclamationmark.shield.fill" : "checkmark.shield.fill")
                                .font(.system(size:23,weight:.medium)).foregroundStyle(alert ? color : Color.safe)
                                .accessibilityHidden(true)
                        }
                    }
                }
                Spacer()
                Button { if r.finished { session.reset() } else { session.stop() } } label:{
                    Text(r.finished ? lang("返回首页","Back to Home") : lang("停止扫描","Stop Scan")).font(.system(size:14,weight:.medium))
                        .foregroundStyle(r.finished ? .white : Color.accent)
                        .frame(width:110,height:38)
                        .background(RoundedRectangle(cornerRadius:11).fill(r.finished ? Color.accent : .white))
                        .overlay(RoundedRectangle(cornerRadius:11).stroke(Color.accent.opacity(0.4)))
                }.buttonStyle(.plain).disabled(session.cancelling)
            }
            if !detail.isEmpty {
                Text(detail).lineLimit(r.finished ? 2 : 1).truncationMode(.middle).help(detail)
                    .foregroundStyle(Color.secondaryInk).font(.system(size:13))
            }
            HStack {
                Text(lang("已扫描","Files scanned")+"  \(r.checked)").monospacedDigit()
                Spacer()
                TimelineView(.periodic(from:r.start,by:1)) { t in Text(lang("用时  ","Elapsed  ")+time(t.date)).monospacedDigit() }
            }.font(.system(size:14,weight:.medium)).foregroundStyle(Color.ink)
            VStack(alignment:.leading,spacing:0) {
                HStack(spacing:24) {
                    Button(lang("威胁","Suspicious files")+"  \(r.threats.count)") {showSkipped=false}.foregroundStyle(showSkipped ? Color.secondaryInk : color)
                    Button(lang("跳过或未完成","Skipped or incomplete")+"  \(r.skipped)") {showSkipped=true}.foregroundStyle(showSkipped ? Color.accent : .secondaryInk)
                    Spacer()
                    if showSkipped && r.skipped>100 { Text(lang("显示前 100 项","First 100 items shown")).font(.caption).foregroundStyle(Color.secondaryInk) }
                }.buttonStyle(.plain).font(.system(size:14,weight:.semibold)).padding(.horizontal,20).frame(height:46)
                Divider().opacity(0.5)
                let list=showSkipped ? r.examples : r.threats
                if list.isEmpty {
                    Text(showSkipped ? lang("暂无跳过的项目","No skipped items") : lang("暂无威胁","No suspicious files")).font(.system(size:14))
                        .foregroundStyle(Color.secondaryInk).frame(maxWidth:.infinity,maxHeight:.infinity)
                } else {
                    ScrollView {
                        LazyVStack(alignment:.leading,spacing:12) {
                            ForEach(list) { item in
                                VStack(alignment:.leading,spacing:4) {
                                    HStack(spacing:8) {
                                        Text(item.reason.text(lang)).foregroundStyle(showSkipped ? Color.ink : color).fontWeight(.medium)
                                        if !showSkipped {
                                            Button { reveal(item.path) } label:{
                                                Image(systemName:"folder.fill").font(.system(size:15))
                                                    .foregroundStyle(Color(0x418EDC))
                                                    .frame(width:27,height:23).contentShape(Rectangle())
                                            }.buttonStyle(.plain)
                                                .help(lang("在访达中显示","Show in Finder"))
                                                .accessibilityLabel(lang("在访达中显示","Show in Finder")+" "+item.path)
                                        }
                                    }
                                    Text(item.path).foregroundStyle(Color.secondaryInk).textSelection(.enabled)
                                }.font(.system(size:13)).frame(maxWidth:.infinity,alignment:.leading)
                            }
                        }.padding(18)
                    }
                }
            }.frame(maxWidth:.infinity,maxHeight:.infinity).background(RoundedRectangle(cornerRadius:14).fill(.white.opacity(0.85)))
                .overlay(RoundedRectangle(cornerRadius:14).stroke(Color(0xDFECEB)))
        }.padding(.horizontal,48).padding(.top,19).padding(.bottom,30)
        .alert(lang("无法打开所在文件夹","Cannot open the containing folder"),isPresented:$missingFolder) {
            Button(lang("好","OK"),role:.cancel) {}
        } message:{
            Text(lang("文件夹可能已移动，或磁盘已断开连接。","The folder may have moved or the drive may be disconnected."))
        }
        .onChange(of:r.finished) { _, done in
            if done { showSkipped=r.threats.isEmpty && r.skipped>0 }
        }
    }
}
struct Root:View {
    @ObservedObject var session:Session
    var body:some View {
        Shell(lang:$session.lang,date:session.date ?? session.lang("不可用","Unavailable")) {
            if session.mode != nil { ReportView(session:session) }
            else { Home(lang:session.lang,start:session.choose) }
        }
        .disabled(session.confirmClose || session.quitting)
        .accessibilityHidden(session.confirmClose)
        .overlay {
            if session.confirmClose { ExitPrompt(session:session) }
        }.environment(\.locale,Locale(identifier:session.lang.rawValue)).ignoresSafeArea()
    }
}
