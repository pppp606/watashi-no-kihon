import Foundation
import Testing
@testable import SeriesShared

@Test func まとめて頼んだものは半額() throws {
    let s = SeriesSettings()
    let u = SeriesUsage(at: Date(), app: "私のミュージック", model: "claude-sonnet-5-6", input: 1000, output: 3000)
    var b = u; b.batch = true
    let full = try #require(s.costYen(u)), half = try #require(s.costYen(b))
    #expect(abs(full - half * 2) < 1e-9)
}

@Test func 印のない前の記録も読める() throws {
    let d = JSONDecoder(); d.dateDecodingStrategy = .iso8601
    let u = try d.decode(SeriesUsage.self, from: Data(#"{"at":"2026-12-25T00:00:00Z","app":"a","model":"m","input":1,"cacheRead":0,"cacheWrite":0,"output":1}"#.utf8))
    #expect(u.batch == nil)
}
