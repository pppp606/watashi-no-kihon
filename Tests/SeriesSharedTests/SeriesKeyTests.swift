import Testing
@testable import SeriesShared

@Suite struct SeriesKeyTests {
    /// 説明文は決まった語だけにし、キーの一部が入っていてもログに残らない
    @Test func rejectionReasons() {
        #expect(SeriesKeyRejection.reason("invalid x-api-key") == "invalid")
        #expect(SeriesKeyRejection.reason("Incorrect API key provided: sk-ab***yz") == "invalid")
        #expect(SeriesKeyRejection.reason("API key expired. Please renew the API key.") == "expired")
        #expect(SeriesKeyRejection.reason("This API key is disabled") == "disabled")
        #expect(SeriesKeyRejection.reason("something sk-secret") == "other")
        #expect(SeriesKeyRejection.reason(nil) == "none" && SeriesKeyRejection.reason("") == "none")
    }
}
