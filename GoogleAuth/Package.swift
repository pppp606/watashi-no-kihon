// swift-tools-version: 6.0
import PackageDescription

/// Google 認証の共通処理。Google の SDK を取り込むので、watashi-no-kihon 本体とは別のパッケージにする
/// （Google と連携するアプリだけが ../watashi-no-kihon/GoogleAuth を参照する）
let package = Package(
    name: "GoogleAuth",
    platforms: [.iOS(.v18)],
    products: [.library(name: "SeriesGoogle", targets: ["SeriesGoogle"])],
    dependencies: [
        .package(name: "watashi-no-kihon", path: ".."),
        .package(url: "https://github.com/google/GoogleSignIn-iOS", from: "9.2.0"),
    ],
    targets: [
        .target(name: "SeriesGoogle", dependencies: [
            .product(name: "SeriesShared", package: "watashi-no-kihon"),
            .product(name: "GoogleSignIn", package: "GoogleSignIn-iOS"),
        ]),
    ]
)
