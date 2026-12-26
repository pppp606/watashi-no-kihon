import Foundation

/// ログの値。数・真偽・短い決まった語だけを入れる（自由に書かれた文章・地名・位置・キーは入れない）
public enum SeriesLogValue: Codable, Sendable, Equatable, ExpressibleByIntegerLiteral, ExpressibleByFloatLiteral,
                            ExpressibleByBooleanLiteral, ExpressibleByStringLiteral {
    case int(Int), double(Double), bool(Bool), tag(String)

    public init(integerLiteral v: Int) { self = .int(v) }
    public init(floatLiteral v: Double) { self = .double(v) }
    public init(booleanLiteral v: Bool) { self = .bool(v) }
    public init(stringLiteral v: String) { self = .tag(v) }
    public static func tag(of v: String) -> SeriesLogValue { .tag(String(v.prefix(40))) }
    public static func num(_ v: Double) -> SeriesLogValue { .double((v * 1000).rounded() / 1000) }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        switch self {
        case .int(let v): try c.encode(v)
        case .double(let v): try c.encode(v)
        case .bool(let v): try c.encode(v)
        case .tag(let v): try c.encode(String(v.prefix(40)))
        }
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        if let v = try? c.decode(Bool.self) { self = .bool(v) }
        else if let v = try? c.decode(Int.self) { self = .int(v) }
        else if let v = try? c.decode(Double.self) { self = .double(v) }
        else { self = .tag(try c.decode(String.self)) }
    }
}

/// アプリの利用状況のログ。アプリ自身の場所（Library/Logs/series/日付.jsonl）に1日1ファイルで書き、30日で消す。
/// 定期点検（watashi-no-kihon/review-routine.md）で Mac から取り出して読む。
/// 書くのは種類・回数・時間・数値だけ。自由に書かれた文章（目標・予定・チャット）・地名・位置・キーは書かない
public enum SeriesLog {
    public struct Entry: Codable, Sendable, Equatable {
        public var at: Date
        /// 起動ごとの識別子（8文字）
        public var s: String
        /// 出来事の名前（例 "launch" "screen" "tap" "llm" "error"）
        public var e: String
        public var f: [String: SeriesLogValue]
    }

    nonisolated(unsafe) private static var session = String(UUID().uuidString.prefix(8))
    nonisolated(unsafe) private static var screenName: String?
    nonisolated(unsafe) private static var screenSince = Date()
    nonisolated(unsafe) private static var base: URL? = defaultDirectory
    private static let queue = DispatchQueue(label: "series.log")
    private static let activeKey = "series.log.active"
    static let keepDays = 30

    static var defaultDirectory: URL? {
        FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask).first?
            .appendingPathComponent("Logs/series", isDirectory: true)
    }

    /// テスト用：書き出す場所を変える
    public static func useDirectory(_ url: URL?) { queue.sync { base = url } }

    /// 起動時に一度呼ぶ。前回が前面のまま終わっていたら（落ちた可能性）その旨も書く
    public static func start(defaults: UserDefaults = .standard, now: Date = Date()) {
        let info = Bundle.main.infoDictionary ?? [:]
        let prevActive = defaults.bool(forKey: activeKey)
        var f: [String: SeriesLogValue] = [
            "ver": .tag(of: info["CFBundleShortVersionString"] as? String ?? ""),
            "build": .tag(of: info["CFBundleVersion"] as? String ?? ""),
            "os": .tag(of: ProcessInfo.processInfo.operatingSystemVersionString),
            "prevUnclean": .bool(prevActive),
        ]
        if let p = processStart { f["sinceProcessStartMs"] = .int(Int(now.timeIntervalSince(p) * 1000)) }
        event("launch", f, now: now)
        prune(now: now)
    }

    /// 前面に来た・後ろに回ったとき（scenePhase）
    public static func phase(active: Bool, defaults: UserDefaults = .standard, now: Date = Date()) {
        defaults.set(active, forKey: activeKey)
        if active {
            screenSince = now
            event("active", now: now)
        } else {
            var f: [String: SeriesLogValue] = [:]
            if let n = screenName { f["screen"] = .tag(of: n); f["sec"] = .num(now.timeIntervalSince(screenSince)) }
            event("background", f, now: now)
        }
    }

    /// 画面が替わったとき。前の画面にいた時間も書く
    public static func screen(_ name: String, now: Date = Date()) {
        guard name != screenName else { return }
        var f: [String: SeriesLogValue] = ["name": .tag(of: name)]
        if let p = screenName { f["prev"] = .tag(of: p); f["prevSec"] = .num(now.timeIntervalSince(screenSince)) }
        screenName = name
        screenSince = now
        event("screen", f, now: now)
    }

    /// 操作（ボタン・設定の変更など）
    public static func tap(_ name: String, _ f: [String: SeriesLogValue] = [:]) {
        var f = f
        f["name"] = .tag(of: name)
        event("tap", f)
    }

    /// エラー。where は場所の決まった語、kind はエラーの種類（型名など。メッセージ本文は入れない）
    public static func error(_ place: String, _ error: Error? = nil, _ f: [String: SeriesLogValue] = [:]) {
        var f = f
        f["where"] = .tag(of: place)
        if let error { f["kind"] = .tag(of: kind(of: error)) }
        event("error", f)
    }

    /// LLM の呼び出し。purpose は用途（スキーマ名など）、result は ok / error の種類
    public static func llm(purpose: String, model: String, seconds: Double, result: String,
                           input: Int? = nil, output: Int? = nil, cacheRead: Int? = nil) {
        var f: [String: SeriesLogValue] = ["purpose": .tag(of: purpose), "model": .tag(of: model), "sec": .num(seconds), "result": .tag(of: result)]
        if let input { f["in"] = .int(input) }
        if let output { f["out"] = .int(output) }
        if let cacheRead { f["cacheRead"] = .int(cacheRead) }
        event("llm", f)
    }

    /// エラーの種類を、本文を含めずに短く表す（例 "URLError.-1001" "LLMError.timeout"）
    public static func kind(of error: Error) -> String {
        let ns = error as NSError
        let type = String(describing: Swift.type(of: error))
        if ns.domain == NSURLErrorDomain { return "URLError.\(ns.code)" }
        // Objective-C 由来のエラー（Core Location など）は、型名でなくドメインとコードで表す
        if type == "NSError" || type.hasPrefix("__") { return "\(ns.domain).\(ns.code)" }
        let caseName = String(describing: error).split(separator: "(").first.map(String.init) ?? ""
        return caseName.isEmpty || caseName.count > 30 ? "\(type).\(ns.code)" : "\(type).\(caseName)"
    }

    public static func event(_ name: String, _ f: [String: SeriesLogValue] = [:], now: Date = Date()) {
        let entry = Entry(at: now, s: session, e: name, f: f)
        queue.async { write(entry) }
    }

    /// 書き終わるのを待つ（テスト用）
    public static func flush() { queue.sync {} }

    private static func fileURL(_ dir: URL, _ date: Date) -> URL {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian); f.locale = Locale(identifier: "en_US_POSIX"); f.dateFormat = "yyyy-MM-dd"
        return dir.appendingPathComponent(f.string(from: date) + ".jsonl")
    }

    private static func write(_ entry: Entry) {
        guard let dir = base else { return }
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let enc = JSONEncoder()
        enc.dateEncodingStrategy = .iso8601
        enc.outputFormatting = .sortedKeys
        guard var line = try? enc.encode(entry) else { return }
        line.append(0x0A)
        let url = fileURL(dir, entry.at)
        if let h = try? FileHandle(forWritingTo: url) {
            defer { try? h.close() }
            _ = try? h.seekToEnd()
            try? h.write(contentsOf: line)
        } else {
            try? line.write(to: url)
        }
    }

    /// 30日より古いファイルを消す
    static func prune(now: Date) {
        queue.async {
            guard let dir = base, let files = try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil) else { return }
            let limit = fileURL(dir, now.addingTimeInterval(-Double(keepDays) * 86400)).lastPathComponent
            for u in files where u.pathExtension == "jsonl" && u.lastPathComponent < limit { try? FileManager.default.removeItem(at: u) }
        }
    }

    /// 読み出し（Mac の点検ツールとテスト用）
    public static func load(_ dir: URL) -> [Entry] {
        guard let files = try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil) else { return [] }
        let dec = JSONDecoder(); dec.dateDecodingStrategy = .iso8601
        return files.filter { $0.pathExtension == "jsonl" }.sorted { $0.lastPathComponent < $1.lastPathComponent }.flatMap { u -> [Entry] in
            guard let t = try? String(contentsOf: u, encoding: .utf8) else { return [] }
            return t.split(separator: "\n").compactMap { try? dec.decode(Entry.self, from: Data($0.utf8)) }
        }
    }

    /// プロセスが始まった時刻（起動にかかった時間を測るため）
    static var processStart: Date? {
        var info = kinfo_proc()
        var size = MemoryLayout<kinfo_proc>.stride
        var mib: [Int32] = [CTL_KERN, KERN_PROC, KERN_PROC_PID, getpid()]
        guard sysctl(&mib, 4, &info, &size, nil, 0) == 0 else { return nil }
        let t = info.kp_proc.p_starttime
        return Date(timeIntervalSince1970: Double(t.tv_sec) + Double(t.tv_usec) / 1_000_000)
    }
}
