import SwiftUI

struct AboutView: View {
    let lang: Language
    private let project = URL(string:"https://github.com/flythemoon/SilverWolf999")!
    private var version: String {
        Bundle.main.object(forInfoDictionaryKey:"CFBundleShortVersionString") as? String ?? "0.2.2"
    }
    var body: some View {
        VStack(alignment:.leading, spacing:13) {
            Text(lang.appName+"  v"+version).font(.system(size:16,weight:.semibold))
                .foregroundStyle(Color.ink)
            VStack(alignment:.leading,spacing:4) {
                Text(lang("银狼999扫描器使用ClamAV引擎，版本1.4.7。若要检查更新，请前往",
                          "Silver Wolf 999 Scanner uses ClamAV 1.4.7.\nTo check for updates, visit"))
                HStack(spacing:3) {
                    Link(destination:project) {
                        Text(verbatim:project.absoluteString).underline().lineLimit(1).minimumScaleFactor(0.9)
                    }.foregroundStyle(Color(0x4936A6)).help(lang("在浏览器中打开 GitHub","Open GitHub in your browser"))
                    if lang == .chinese { Text("查看。") }
                }
            }
            Text(lang("快速扫描将检查下载目录、用户及系统启动项。全盘扫描会扫描启动盘的可读目录，不会扫描外接卷、符号链接和部分系统虚拟目录。若要对这些地方进行扫描，请使用自定义扫描。",
                      "Quick Scan checks Downloads and startup items for both the current user and the system. Full Scan checks readable folders on the startup disk, skipping external volumes, symbolic links and some virtual system directories. Use Custom Scan to select other locations or the actual target of a symbolic link."))
            Text(lang("银狼999扫描器不会对电脑上的文件进行更改，若要对威胁采取措施，请手动前往对应文件夹进行删除，扫描器会列出对应文件夹并提供快捷跳转功能。文件的权限、加密和引擎限制可能影响检测结果。",
                      "Silver Wolf 999 Scanner leaves scanned files unchanged. To remove a threat, delete the file manually in its folder. Each result shows the path and a shortcut to that folder. File permissions, encryption and engine limits may affect detection."))
            Divider()
            HStack(spacing:0) {
                Link(destination:URL(string:"https://opensource.org/license/gpl-2.0")!) {
                    Text(lang("软件许可 GPL v2","Software license: GPL v2")).underline()
                }.frame(maxWidth:.infinity).help(lang("查看 GPL v2 许可全文","Read the GPL v2 license"))
                Link(destination:project) {
                    Text(lang("GitHub链接","GitHub link")).underline()
                }.frame(maxWidth:.infinity).help(project.absoluteString)
            }.font(.system(size:13.5,weight:.medium)).foregroundStyle(Color(0x4936A6))
        }
        .foregroundStyle(Color(0x3A4660))
        .font(.system(size:13.5)).lineSpacing(3)
        .frame(width:454,alignment:.leading).fixedSize(horizontal:false,vertical:true)
        .padding(20)

    }
}
