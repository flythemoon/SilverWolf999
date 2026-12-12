import Foundation

// Keep the language in memory for this launch only.
enum Language: String, CaseIterable {
    case chinese = "zh-Hans", english = "en"
    static var initial: Language {
        Locale.preferredLanguages.first?.lowercased().hasPrefix("en") == true ? .english : .chinese
    }
    var other: Language { self == .chinese ? .english : .chinese }
    var name: String { self("中文","English") }
    var appName: String { self("银狼999扫描器","Silver Wolf 999 Scanner") }
    func callAsFunction(_ chinese: String, _ english: String) -> String {
        self == .chinese ? chinese : english
    }
}

// A finished report can change languages without rerunning the scan.
// Paths, detection names and external diagnostic codes stay verbatim.
struct ScanText: Sendable {
    let chinese: String
    let english: String
    init(_ chinese: String, _ english: String) {
        self.chinese = chinese
        self.english = english
    }
    init(verbatim value: String) { self.init(value, value) }
    func text(_ language: Language) -> String { language(chinese, english) }
}
