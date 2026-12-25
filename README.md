# 私の基本

「私の〇〇」シリーズ（生活の個別の用途に特化した、本人だけが使う iPhone アプリ）の共通ドキュメント。

| ファイル | 役割 |
|---|---|
| series-instructions.md | シリーズ開発時の指示まとめ（画面に置かないもの、画面の作り方、LLM、APIキーとセキュリティ、アイコン、進め方） |
| watashi-ui.md | シリーズ共通のデザイン仕様 |

## Swift パッケージ

| プロダクト | 中身 |
|---|---|
| SeriesShared | シリーズで共有する決まり：API キーの置き場所（キーチェーンのアクセスグループ）、LLM の利用の記録（App Group）、単価、月の上限。管理は私のAPI |
| WatashiUI | シリーズ共通のデザイントークンと汎用コンポーネント（`watashi-ui.md`） |

各アプリはフォルダの場所で参照する（XcodeGen の `packages: WatashiKihon: path: ../watashi-no-kihon`、パッケージ内からは `.package(path: "../../../watashi-no-kihon")`）。`swift test` で WatashiUI のテストが走る。

## 使い方

各アプリのリポジトリを、このリポジトリと同じ親ディレクトリ（~/Dev）に並べて置く。各アプリの AGENTS.md は冒頭で `../watashi-no-kihon/series-instructions.md` と `../watashi-no-kihon/watashi-ui.md` を読むよう指示している。アプリごとの指示は、そのアプリの AGENTS.md に書く。

## シリーズのアプリ

- [私の山](https://github.com/pppp606/watashi-no-yama)：登山
- [私のラン](https://github.com/pppp606/watashi-no-run)：ランニング（声のコーチ）
- [私のAPI](https://github.com/pppp606/watashi-no-api)：LLM の API キーと使用額の管理
