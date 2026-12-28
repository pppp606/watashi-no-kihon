import Foundation
import GoogleSignIn
import Observation
import SeriesShared
import UIKit

/// 1つのアプリの Google 連携：接続・復元・トークンの更新・解除と、状態の記録。
/// トークンは SDK がアプリのキーチェーン（entitlements の先頭のグループ＝アプリ専用）に置く。シリーズ共有の場所には状態だけを書く
@MainActor @Observable
public final class SeriesGoogle {
    public enum Failure: Error { case notConfigured, needsAuth, scopeDenied, cancelled, offline }

    public private(set) var link: SeriesLink
    @ObservationIgnored private let scopes: [String]
    @ObservationIgnored private var restored = false

    public init(app: String, service: String, scopes: [String]) {
        self.scopes = scopes
        link = SeriesLink.load(app) ?? SeriesLink(app: app, service: service, state: .disconnected)
    }

    /// Info.plist に OAuth クライアント ID が入っているか
    public static var isConfigured: Bool {
        (Bundle.main.object(forInfoDictionaryKey: "GIDClientID") as? String)?.hasSuffix(".apps.googleusercontent.com") == true
    }

    public static func handle(_ url: URL) -> Bool { GIDSignIn.sharedInstance.handle(url) }

    /// 使えるトークン。前回の認証を復元し、切れていれば更新する。画面は出さない
    public func token() async throws -> String {
        guard Self.isConfigured else { throw Failure.notConfigured }
        do {
            if !restored || GIDSignIn.sharedInstance.currentUser == nil {
                _ = try await GIDSignIn.sharedInstance.restorePreviousSignIn()
                restored = true
            }
            guard let u = GIDSignIn.sharedInstance.currentUser else { throw Failure.needsAuth }
            guard granted(u) else { throw Failure.scopeDenied }
            return try await u.refreshTokensIfNeeded().accessToken.tokenString
        } catch {
            let f = classify(error)
            if f == .needsAuth || f == .scopeDenied { set(link.state == .disconnected ? .disconnected : .needsAuth) }
            throw f
        }
    }

    /// 連携先が実際に応答したとき
    public func confirmed() { set(.connected, checked: Date()) }
    /// 連携先に拒まれたとき
    public func rejected() { set(.needsAuth) }

    public func connect(from vc: UIViewController) async throws {
        guard Self.isConfigured else { throw Failure.notConfigured }
        do {
            let r = try await GIDSignIn.sharedInstance.signIn(withPresenting: vc, hint: nil, additionalScopes: scopes)
            restored = true
            guard granted(r.user) else { throw Failure.scopeDenied }
            set(.connected, checked: Date())
        } catch { throw classify(error) }
    }

    /// 本人が操作したときだけ呼ぶ。Google 側の許可の取り消しに失敗しても端末のトークンは消す。戻り値は取り消せたか
    public func disconnect() async -> Bool {
        if GIDSignIn.sharedInstance.currentUser == nil { _ = try? await GIDSignIn.sharedInstance.restorePreviousSignIn() }
        var revoked = false
        do { try await GIDSignIn.sharedInstance.disconnect(); revoked = true } catch {}
        GIDSignIn.sharedInstance.signOut()
        restored = false
        link.checkedAt = nil
        set(.disconnected)
        return revoked
    }

    private func granted(_ u: GIDGoogleUser) -> Bool { Set(scopes).isSubset(of: u.grantedScopes ?? []) }

    private func set(_ s: SeriesLink.State, checked: Date? = nil) {
        link.state = s
        if let checked { link.checkedAt = checked }
        try? link.save()
    }

    /// 通信の失敗と、認証のやり直しが必要な失敗を分ける
    private func classify(_ e: Error) -> Failure {
        if let f = e as? Failure { return f }
        let n = e as NSError
        if n.domain == kGIDSignInErrorDomain {
            if n.code == GIDSignInError.canceled.rawValue { return .cancelled }
            if n.code == GIDSignInError.hasNoAuthInKeychain.rawValue { return .needsAuth }
        }
        // AppAuth：トークンの更新が拒まれた（invalid_grant など）
        if n.domain == "org.openid.appauth.oauth_token" { return .needsAuth }
        return .offline
    }
}
