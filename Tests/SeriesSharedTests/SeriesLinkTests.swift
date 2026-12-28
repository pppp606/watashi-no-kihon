import Foundation
import Testing
@testable import SeriesShared

@Suite struct SeriesLinkTests {
    @Test func savesOnlyWhatTheListNeeds() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: dir) }
        #expect(SeriesLink.load("私のQR", in: dir) == nil)
        let l = SeriesLink(app: "私のQR", service: "Gmail", state: .connected, checkedAt: Date(timeIntervalSince1970: 1_796_871_600))
        try l.save(in: dir)
        #expect(SeriesLink.load("私のQR", in: dir) == l)
        let d = try Data(contentsOf: dir.appendingPathComponent("links/私のQR.json"))
        let keys = try #require(JSONSerialization.jsonObject(with: d) as? [String: Any]).keys
        #expect(Set(keys) == ["app", "service", "state", "checkedAt"])
    }
}
