# 私の基本

「私の〇〇」シリーズ（生活の個別の用途に特化した、本人だけが使う iPhone アプリ）の共通ドキュメント。

| ファイル | 役割 |
|---|---|
| series-instructions.md | シリーズ開発時の指示まとめ（画面に置かないもの、画面の作り方、LLM、APIキーとセキュリティ、アイコン、進め方、声） |
| watashi-ui.md | シリーズ共通のデザイン仕様 |
| review-routine.md | 毎日の定期点検の手順（iPhone のログ → 直す → PR → 動画） |

## Swift パッケージ

| プロダクト | 中身 |
|---|---|
| SeriesShared | シリーズで共有する決まり：API キーの置き場所（キーチェーンのアクセスグループ）、LLM の利用の記録（App Group）、単価、月の上限。管理は私のAPI |
| WatashiUI | シリーズ共通のデザイントークンと汎用コンポーネント（`watashi-ui.md`） |
| SeriesShared の `SeriesLog` | 利用状況のログ（アプリ自身の場所、30日。文章・地名・位置・キーは書かない） |
| SeriesShared の `SeriesLink` | アプリごとの外部サービスとの連携の状態と確認日時（App Group）。トークンやアカウントの情報は入れない。私のAPI が一覧に出す |
| `GoogleAuth/` の SeriesGoogle（別パッケージ） | Google の認証・トークン更新・解除の共通処理。Google の SDK を取り込むので本体と分け、連携するアプリだけが `../watashi-no-kihon/GoogleAuth` を参照する |
| watashi-routine（実行ファイル、Mac） | 定期点検の道具：その日の LLM の費用、取り出したログの要約 |

各アプリはフォルダの場所で参照する（XcodeGen の `packages: WatashiKihon: path: ../watashi-no-kihon`、パッケージ内からは `.package(path: "../../../watashi-no-kihon")`）。`swift test` で SeriesShared と WatashiUI のテストが走る。

## 定期点検

`routine/`（スクリプト）と `review-video/`（PR の動画の雛形、Remotion）。手順は `review-routine.md`。登録は `routine/install.sh`、やめるときは `routine/install.sh --remove`、手で1回動かすときは `routine/run.sh --now`。

## 使い方

各アプリのリポジトリを、このリポジトリと同じ親ディレクトリ（~/Dev）に並べて置く。各アプリの AGENTS.md は冒頭で `../watashi-no-kihon/series-instructions.md` と `../watashi-no-kihon/watashi-ui.md` を読むよう指示している。アプリごとの指示は、そのアプリの AGENTS.md に書く。

## シリーズのアプリ

- [私のAPI](https://github.com/pppp606/watashi-no-api)：LLM の API キーと使用額、外部サービスとの連携の管理
- [私の声](https://github.com/pppp606/watashi-no-koe)：好みの声を作って保存し、ほかのアプリの読み上げに使う
- [私の山](https://github.com/pppp606/watashi-no-yama)：登山
- [私のラン](https://github.com/pppp606/watashi-no-run)：ランニング（声のコーチ）
- [私のQR](https://github.com/pppp606/watashi-no-qr)：毎日の QR と、メールで届くチケット
- 私のミュージック（非公開）：Amazon Music と radiko を1つのアプリで聴く
