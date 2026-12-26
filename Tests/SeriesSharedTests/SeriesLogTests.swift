import Foundation
import Testing
@testable import SeriesShared

@Suite(.serialized) struct SeriesLogTests {
    @Test func writesAndReads() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        SeriesLog.useDirectory(dir)
        defer { SeriesLog.useDirectory(nil); try? FileManager.default.removeItem(at: dir) }
        let d = UserDefaults(suiteName: UUID().uuidString)!
        d.set(true, forKey: "series.log.active")
        SeriesLog.start(defaults: d)
        SeriesLog.screen("run")
        SeriesLog.screen("log")
        SeriesLog.tap("send", ["len": 12])
        SeriesLog.llm(purpose: "run_policy", model: "claude-opus-5-6", seconds: 3.21, result: "ok", input: 100, output: 20)
        SeriesLog.error("save", URLError(.timedOut))
        SeriesLog.flush()
        let e = SeriesLog.load(dir)
        #expect(e.map(\.e) == ["launch", "screen", "screen", "tap", "llm", "error"])
        #expect(e[0].f["prevUnclean"] == .bool(true))
        #expect(e[2].f["prev"] == .tag("run"))
        #expect(e[4].f["in"] == .int(100))
        #expect(e[5].f["kind"] == .tag("URLError.-1001"))
    }

    @Test func objcErrorKind() {
        #expect(SeriesLog.kind(of: NSError(domain: "kCLErrorDomain", code: 0)) == "kCLErrorDomain.0")
    }

    @Test func tagsAreShort() throws {
        let long = String(repeating: "あ", count: 100)
        let data = try JSONEncoder().encode(SeriesLogValue.tag(long))
        #expect(try JSONDecoder().decode(String.self, from: data).count == 40)
    }
}
