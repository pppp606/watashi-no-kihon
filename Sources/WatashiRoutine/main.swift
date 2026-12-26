import Foundation
import SeriesShared

// 定期点検の道具（Mac で動かす）
//   watashi-routine spent [YYYY-MM-DD]   その日の LLM の費用（USD）。点検の帳簿とシミュレータの記録を合わせる
//   watashi-routine summarize <dir>...   iPhone から取り出したログ（Library/Logs/series）の要約

let home = FileManager.default.homeDirectoryForCurrentUser
let routineDir = home.appendingPathComponent("Dev/.watashi-routine")
let args = Array(CommandLine.arguments.dropFirst())

func day(_ s: String?) -> String {
    if let s { return s }
    let f = DateFormatter(); f.locale = Locale(identifier: "en_US_POSIX"); f.dateFormat = "yyyy-MM-dd"
    return f.string(from: Date())
}

func sameDay(_ d: Date, _ ymd: String) -> Bool {
    let f = DateFormatter(); f.locale = Locale(identifier: "en_US_POSIX"); f.dateFormat = "yyyy-MM-dd"
    return f.string(from: d) == ymd
}

/// 点検の帳簿（Mac での実 API テスト）と、すべてのシミュレータの App Group の利用の記録
func usageBases() -> [URL] {
    var out = [routineDir.appendingPathComponent("llm")]
    let sims = home.appendingPathComponent("Library/Developer/CoreSimulator/Devices")
    for dev in (try? FileManager.default.contentsOfDirectory(at: sims, includingPropertiesForKeys: nil)) ?? [] {
        let groups = dev.appendingPathComponent("data/Containers/Shared/AppGroup")
        for g in (try? FileManager.default.contentsOfDirectory(at: groups, includingPropertiesForKeys: nil)) ?? [] {
            if FileManager.default.fileExists(atPath: g.appendingPathComponent("usage").path) { out.append(g) }
        }
    }
    return out
}

switch args.first {
case "spent":
    let ymd = day(args.dropFirst().first)
    let s = SeriesSettings()
    var byApp: [String: Double] = [:]
    var unknown = 0
    for b in usageBases() {
        for u in SeriesUsageLog.load(in: b) where sameDay(u.at, ymd) {
            guard let yen = s.costYen(u) else { unknown += 1; continue }
            byApp[u.app, default: 0] += yen / s.yenPerUSD
        }
    }
    let total = byApp.values.reduce(0, +)
    print(String(format: "%.4f", total))
    for (k, v) in byApp.sorted(by: { $0.key < $1.key }) { FileHandle.standardError.write(Data(String(format: "  %@ %.4f USD\n", k, v).utf8)) }
    if unknown > 0 { FileHandle.standardError.write(Data("  単価の分からない呼び出し \(unknown)回\n".utf8)) }

case "summarize":
    for path in args.dropFirst() {
        let dir = URL(fileURLWithPath: path)
        let e = SeriesLog.load(dir)
        print("== \(path)（\(e.count)件、\(e.first.map { "\($0.at)" } ?? "-") 〜 \(e.last.map { "\($0.at)" } ?? "-")）")
        func tag(_ v: SeriesLogValue?) -> String { if case .tag(let t)? = v { return t }; return "?" }
        func num(_ v: SeriesLogValue?) -> Double? {
            switch v { case .int(let i)?: Double(i); case .double(let d)?: d; default: nil }
        }
        let launches = e.filter { $0.e == "launch" }
        print("起動 \(launches.count)回、前回が前面のまま終わっていた \(launches.filter { $0.f["prevUnclean"] == .bool(true) }.count)回")
        let startMs = launches.compactMap { num($0.f["sinceProcessStartMs"]) }
        if !startMs.isEmpty { print("起動からログ開始まで 中央値 \(Int(startMs.sorted()[startMs.count / 2]))ms") }
        var screens: [String: (n: Int, sec: Double)] = [:]
        for x in e where x.e == "screen" {
            screens[tag(x.f["name"]), default: (0, 0)].n += 1
            if let p = x.f["prev"], let s = num(x.f["prevSec"]) { screens[tag(p), default: (0, 0)].sec += s }
        }
        for x in e where x.e == "background" { if let n = x.f["screen"], let s = num(x.f["sec"]) { screens[tag(n), default: (0, 0)].sec += s } }
        print("画面（開いた回数・合計秒）:", screens.sorted { $0.value.n > $1.value.n }.map { "\($0.key) \($0.value.n)回 \(Int($0.value.sec))秒" }.joined(separator: " / "))
        var taps: [String: Int] = [:]
        for x in e where x.e == "tap" { taps[tag(x.f["name"]), default: 0] += 1 }
        print("操作:", taps.sorted { $0.value > $1.value }.map { "\($0.key) \($0.value)" }.joined(separator: " / "))
        var llm: [String: (n: Int, fail: Int, sec: Double)] = [:]
        for x in e where x.e == "llm" {
            let k = tag(x.f["purpose"])
            llm[k, default: (0, 0, 0)].n += 1
            if tag(x.f["result"]) != "ok" { llm[k, default: (0, 0, 0)].fail += 1 }
            llm[k, default: (0, 0, 0)].sec += num(x.f["sec"]) ?? 0
        }
        print("LLM（回数・失敗・平均秒）:", llm.sorted { $0.key < $1.key }.map { "\($0.key) \($0.value.n)回 失敗\($0.value.fail) \(String(format: "%.1f", $0.value.sec / Double(max(1, $0.value.n))))秒" }.joined(separator: " / "))
        let failures = e.filter { $0.e == "llm" && tag($0.f["result"]) != "ok" }.map { tag($0.f["result"]) }
        if !failures.isEmpty { print("LLM の失敗の種類:", Dictionary(grouping: failures, by: { $0 }).map { "\($0.key) \($0.value.count)" }.joined(separator: " / ")) }
        var errors: [String: Int] = [:]
        for x in e where x.e == "error" { errors["\(tag(x.f["where"])) \(tag(x.f["kind"]))", default: 0] += 1 }
        print("エラー:", errors.isEmpty ? "なし" : errors.sorted { $0.value > $1.value }.map { "\($0.key) \($0.value)" }.joined(separator: " / "))
        let other = Dictionary(grouping: e.filter { !["launch", "active", "background", "screen", "tap", "llm", "error"].contains($0.e) }, by: \.e)
        if !other.isEmpty { print("そのほかの出来事:", other.map { "\($0.key) \($0.value.count)" }.sorted().joined(separator: " / ")) }
    }

default:
    print("使い方: watashi-routine spent [YYYY-MM-DD] | summarize <dir>...")
}
