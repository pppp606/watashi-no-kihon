import Foundation

/// アプリごとの外部サービスとの連携の状態。私のAPI の一覧に出すための最小限だけを App Group に置く。
/// トークン・メールアドレス・アカウント名は入れない（トークンは各アプリ専用のキーチェーン）
public struct SeriesLink: Codable, Sendable, Equatable {
    public enum State: String, Codable, Sendable { case connected, needsAuth, disconnected }
    /// アプリの表示名（例「私のQR」）
    public var app: String
    /// 連携先（例「Gmail」）
    public var service: String
    public var state: State
    /// 最後に使えることを確かめた日時
    public var checkedAt: Date?

    public init(app: String, service: String, state: State, checkedAt: Date? = nil) {
        self.app = app; self.service = service; self.state = state; self.checkedAt = checkedAt
    }

    /// 連携を使うアプリと、接続・解除の画面を開く URL
    public struct Client: Sendable, Equatable, Identifiable {
        public var app: String, service: String, open: URL
        public var id: String { app }
    }
    public static let clients = [Client(app: "私のQR", service: "Gmail", open: URL(string: "watashi-qr://google")!)]

    private static func url(_ app: String, _ base: URL?) -> URL? { base?.appendingPathComponent("links/\(app).json") }

    public func save(in base: URL? = SeriesShared.container) throws {
        guard let u = Self.url(app, base) else { return }
        try FileManager.default.createDirectory(at: u.deletingLastPathComponent(), withIntermediateDirectories: true)
        let e = JSONEncoder(); e.dateEncodingStrategy = .iso8601
        try e.encode(self).write(to: u, options: .atomic)
    }

    public static func load(_ app: String, in base: URL? = SeriesShared.container) -> SeriesLink? {
        let d = JSONDecoder(); d.dateDecodingStrategy = .iso8601
        return url(app, base).flatMap { try? Data(contentsOf: $0) }.flatMap { try? d.decode(SeriesLink.self, from: $0) }
    }
}
