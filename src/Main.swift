import SwiftUI

@main
@MainActor
final class Delegate:NSObject, NSApplicationDelegate, NSWindowDelegate {
    let session=Session()
    var window:NSWindow!
    static func main() {
        let app=NSApplication.shared
        let delegate=Delegate()
        app.delegate=delegate
        app.setActivationPolicy(.regular)
        withExtendedLifetime(delegate) { app.run() }
    }
    func applicationDidFinishLaunching(_ notification:Notification) {
        NSApp.appearance=NSAppearance(named:.aqua)
        configureMenu(session.lang)
        session.languageChanged = { [weak self] lang in
            self?.configureMenu(lang)
            self?.window.title=lang.appName
        }
        createWindow()
    }
    private func configureMenu(_ lang:Language) {
        let main=NSMenu(), menu=NSMenu(), root=NSMenuItem()
        main.addItem(root)
        root.submenu=menu
        menu.addItem(withTitle:lang("隐藏银狼999扫描器","Hide Silver Wolf 999 Scanner"),action:#selector(NSApplication.hide(_:)),keyEquivalent:"h")
        menu.addItem(.separator())
        menu.addItem(withTitle:lang("关闭窗口","Close Window"),action:#selector(NSWindow.performClose(_:)),keyEquivalent:"w")
        menu.addItem(withTitle:lang("退出银狼999扫描器","Quit Silver Wolf 999 Scanner"),action:#selector(NSApplication.terminate(_:)),keyEquivalent:"q")
        let edit=NSMenu(title:lang("编辑","Edit"))
        let item=NSMenuItem()
        main.addItem(item)
        item.submenu=edit
        edit.addItem(withTitle:lang("复制","Copy"),action:#selector(NSText.copy(_:)),keyEquivalent:"c")
        edit.addItem(withTitle:lang("全选","Select All"),action:#selector(NSText.selectAll(_:)),keyEquivalent:"a")
        NSApp.mainMenu=main
    }
    private func createWindow() {
        window=NSWindow(contentRect:NSRect(x:0,y:0,width:840,height:502),styleMask:[.titled,.closable,.miniaturizable,.fullSizeContentView],backing:.buffered,defer:false)
        window.title=session.lang.appName
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent=true
        window.titlebarSeparatorStyle = .none
        window.isRestorable=false
        window.isReleasedWhenClosed=false
        window.isMovableByWindowBackground=true
        window.delegate=self
        session.window=window
        let host=NSHostingView(rootView:Root(session:session))
        host.safeAreaRegions=[]
        host.sizingOptions=[]
        window.contentView=host
        window.setContentSize(NSSize(width:840,height:502))
        window.center()
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps:true)
    }
    func applicationWillTerminate(_ notification:Notification) {
        // NSOpenPanel stores the last selected directory and panel dimensions.
        // This app has no persistent settings. Clear only our own preference domain.
        if let identifier=Bundle.main.bundleIdentifier {
            let defaults=UserDefaults.standard
            if let values=defaults.persistentDomain(forName:identifier), !values.isEmpty {
                defaults.removePersistentDomain(forName:identifier)
                defaults.synchronize()
                // Allow the async panel preferences write to finish before checking the file.
                Thread.sleep(forTimeInterval:0.25)
            }
            // cfprefsd may persist an empty dictionary after clearing the domain.
            let ownFile=FileManager.default.homeDirectoryForCurrentUser
                .appendingPathComponent("Library/Preferences")
                .appendingPathComponent(identifier+".plist")
            for _ in 0..<10 {
                guard let data=try? Data(contentsOf:ownFile) else { break }
                if let values=try? PropertyListSerialization.propertyList(from:data,format:nil) as? [String:Any], values.isEmpty {
                    try? FileManager.default.removeItem(at:ownFile)
                    break
                }
                Thread.sleep(forTimeInterval:0.05)
            }
        }
    }
    func applicationSupportsSecureRestorableState(_ app:NSApplication)->Bool { true }
    func applicationShouldSaveApplicationState(_ app:NSApplication)->Bool { false }
    func applicationShouldRestoreApplicationState(_ app:NSApplication)->Bool { false }
    func windowShouldClose(_ sender:NSWindow)->Bool {
        if !session.quitting { NSApp.terminate(nil) }
        return false
    }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender:NSApplication)->Bool { true }
    func applicationShouldTerminate(_ sender:NSApplication)->NSApplication.TerminateReply {
        if !session.quitting {
            if window.isMiniaturized { window.deminiaturize(nil) }
            NSApp.activate(ignoringOtherApps:true)
            window.makeKeyAndOrderFront(nil)
            if let sheet=window.attachedSheet { window.endSheet(sheet,returnCode:.cancel) }
            session.confirmClose=true
            return .terminateCancel
        }
        if session.job==nil { return .terminateNow }
        session.quitting=true
        session.stop()
        return .terminateLater
    }
}
