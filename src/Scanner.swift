import Foundation
import Darwin

struct Issue:Identifiable {
    let id = UUID()
    let path:String
    let reason:ScanText
}
struct Report {
    var message = ScanText("正在准备扫描","Preparing to scan")
    var checked = 0, skipped = 0
    var threats = [Issue]()
    var examples = [Issue]()
    var failure:ScanText?
    var stopped = false
    var finished = false
    var current = ""
    var start = Date()
    var end:Date?
    mutating func skip(_ path:String,_ reason:ScanText) {
        skipped += 1
        if examples.count < 100 { examples.append(Issue(path:path,reason:reason)) }
    }
}

// One worker owns all scan state. Only cancellation crosses threads, under lock.
final class ScanJob: @unchecked Sendable {
    private let lock = NSLock()
    private var cancelled = false
    func cancel() { lock.lock(); cancelled = true; lock.unlock() }
    private var stop:Bool { lock.lock(); defer { lock.unlock() }; return cancelled }
    private static let initialized = cl_init(0)
    static let database = Bundle.main.resourceURL!.appendingPathComponent("Database")
    static var date:String? {
        guard let info = cl_cvdhead(database.appendingPathComponent("daily.cvd").path) else { return nil }
        defer { cl_cvdfree(info) }
        let f = DateFormatter()
        f.locale = Locale(identifier:"en_US_POSIX")
        f.timeZone = TimeZone(secondsFromGMT:0)
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from:Date(timeIntervalSince1970:TimeInterval(info.pointee.stime)))
    }
    private let fm = FileManager.default
    private var report = Report()
    private var last = 0.0
    private var callback:(Report)->Void = {_ in }
    private var temp = ""
    private let appPath = Bundle.main.bundleURL.path
    private var full = false
    private var engine:OpaquePointer?
    private var limit:Int64 = 0
    private var options = cl_scan_options(general:UInt32(CL_SCAN_GENERAL_HEURISTICS),parse:UInt32.max,
        heuristic:UInt32(CL_SCAN_HEURISTIC_EXCEEDS_MAX | CL_SCAN_HEURISTIC_ENCRYPTED_ARCHIVE | CL_SCAN_HEURISTIC_ENCRYPTED_DOC),mail:0,dev:0)
    private func emit(_ force:Bool=false) {
        let t=ProcessInfo.processInfo.systemUptime
        if force || t-last > 0.12 {
            last=t
            callback(report)
        }
    }
    func run(_ mode:Mode,_ paths:[String],progress:@escaping(Report)->Void) {
        callback=progress
        full=mode == .full
        report.start=Date()
        temp=fm.temporaryDirectory.appendingPathComponent("ScanSession-"+UUID().uuidString).path
        var madeTemp=false
        defer {
            if let e=engine { cl_engine_free(e) }
            if madeTemp {
                do { try fm.removeItem(atPath:temp) }
                catch { report.failure=ScanText("无法清理本次临时目录：\(temp)","Could not remove the temporary directory \(temp)") }
            }
            report.finished=true
            report.stopped=stop
            report.end=Date()
            report.current=""
            emit(true)
        }
        do {
            try fm.createDirectory(atPath:temp,withIntermediateDirectories:false,attributes:[.posixPermissions:0o700])
            madeTemp=true
        } catch { report.failure=ScanText("无法创建临时工作目录","Could not create a temporary directory"); return }
        guard Self.initialized == CL_SUCCESS, let e=cl_engine_new() else { report.failure=ScanText("无法启动 ClamAV 引擎","Could not start ClamAV"); return }
        engine=e
        guard cl_engine_set_str(e,CL_ENGINE_TMPDIR,temp)==CL_SUCCESS,
              cl_engine_set_num(e,CL_ENGINE_MAX_SCANTIME,30000)==CL_SUCCESS else { report.failure=ScanText("无法配置扫描引擎","Could not configure the scan engine"); return }
        limit=cl_engine_get_num(e,CL_ENGINE_MAX_FILESIZE,nil)
        var count:UInt32=0
        for name in ["main","daily","bytecode"] {
            if stop { return }
            let path=Self.database.appendingPathComponent(name+".cvd").path
            let result=cl_load(path,e,&count,UInt32(CL_DB_PHISHING | CL_DB_PHISHING_URLS | CL_DB_BYTECODE | CL_DB_OFFICIAL_ONLY))
            if result != CL_SUCCESS { report.failure=ScanText("无法加载 \(name).cvd · "+String(cString:cl_strerror(result)), "Could not load \(name).cvd · "+String(cString:cl_strerror(result))); return }
        }
        if stop { return }
        guard count>0,cl_engine_compile(e)==CL_SUCCESS else { report.failure=ScanText("病毒库初始化失败","Could not initialize the virus database"); return }
        report.message=ScanText("正在扫描","Scanning")
        emit(true)
        for path in paths {
            if stop { break }
            walk(path)
        }
        if !stop {
            report.message=ScanText("正在释放扫描资源…","Finishing scan…")
            emit(true)
        }
    }
    private static let excluded:Set<String>=["/System/Volumes","/Volumes","/dev","/net","/home","/private/var/vm","/private/var/run","/Network"]
    private func walk(_ path:String) {
        if stop { return }
        if path==temp || path==appPath || (full && Self.excluded.contains(path)) { return }
        var statbuf=stat()
        guard lstat(path,&statbuf)==0 else { report.skip(path,ScanText("无法读取文件属性","Could not read file attributes")); return }
        let kind=statbuf.st_mode & S_IFMT
        if kind==S_IFLNK { report.skip(path,ScanText("符号链接","Symbolic link")); return }
        if statbuf.st_flags & UInt32(SF_DATALESS) != 0 { report.skip(path,ScanText("文件未下载到本地","File is not available offline")); return }
        if kind==S_IFDIR {
            let children:[String]
            do { children=try fm.contentsOfDirectory(atPath:path) }
            catch { report.skip(path,ScanText("无法访问目录","Cannot access folder")); return }
            let prefix = path=="/" ? "/" : path+"/"
            for name in children {
                if stop { return }
                autoreleasepool { walk(prefix+name) }
            }
        } else if kind==S_IFREG {
            report.current=path
            emit()
            if statbuf.st_size>limit && limit>0 { report.skip(path,ScanText("超出引擎文件大小限制（\(limit/1048576) MB）","Exceeds the file size limit (\(limit/1048576) MB)")); return }
            let fd=open(path,O_RDONLY | O_CLOEXEC | O_NOFOLLOW | O_NONBLOCK)
            guard fd>=0 else { report.skip(path,ScanText("无法打开文件","Could not open file")); return }
            defer { close(fd) }
            var actual=stat()
            guard fstat(fd,&actual)==0, actual.st_mode & S_IFMT == S_IFREG,
                  actual.st_ino==statbuf.st_ino,actual.st_dev==statbuf.st_dev else { report.skip(path,ScanText("文件已变动","File changed during the scan")); return }
            var threat:UnsafePointer<CChar>?
            let status=cl_scandesc(fd,path,&threat,nil,engine,&options)
            if status==CL_VIRUS {
                let name=threat.map{String(cString:$0)} ?? "未知威胁"
                if name.hasPrefix("Heuristics.Limits.Exceeded") || name.hasPrefix("Heuristics.Encrypted") {
                    report.skip(path,name.contains("Encrypted") ? ScanText("内容已加密","Encrypted content") : ScanText("超出引擎解析限制","Exceeded engine limits"))
                } else {
                    report.checked+=1
                    report.threats.append(Issue(path:path,reason:threat == nil ? ScanText("未知威胁","Unknown threat") : ScanText(verbatim:name)))
                }
            } else if status==CL_CLEAN { report.checked+=1 }
            else { let error=String(cString:cl_strerror(status)); report.skip(path,ScanText("扫描错误 · "+error,"Scan error · "+error)) }
        } else { report.skip(path,ScanText("特殊文件","Special file")) }
    }
}
