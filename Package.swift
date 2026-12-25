// swift-tools-version: 6.0
import PackageDescription

/// 「私の〇〇」シリーズで共有するコード。各アプリは隣に置いたこのリポジトリをフォルダの場所で参照する（../watashi-no-kihon）
let package = Package(
    name: "watashi-no-kihon",
    defaultLocalization: "ja",
    platforms: [.iOS(.v18), .macOS(.v15)],
    products: [
        .library(name: "SeriesShared", targets: ["SeriesShared"]),
        .library(name: "WatashiUI", targets: ["WatashiUI"]),
    ],
    targets: [
        /// シリーズで共有する決まり（API キーの置き場所、利用の記録、単価、月の上限）。管理は私のAPI
        .target(name: "SeriesShared"),
        /// シリーズ共通のデザイントークンと汎用コンポーネント（watashi-ui.md）
        .target(name: "WatashiUI"),
        .testTarget(name: "WatashiUITests", dependencies: ["WatashiUI"]),
    ]
)
