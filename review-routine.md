# 定期点検（毎日、朝10時以降に1回）

「私の〇〇」シリーズのアプリを、iPhone のログから点検し、直すものがあれば PR にする手順。
Mac の launchd が `routine/run.sh` を起動し、Claude Code（画面なし、`claude -p`）がこの文書に沿って作業する。手で `routine/run.sh --now` としても動く。

## 動く条件（run.sh が確かめる）
- 10時以降。その日にまだ済んでいない（`~/Dev/.watashi-routine/stamps/日付`）。1日に試すのは3回まで
- iPhone から1つ以上のアプリのログを取り出せた（同じ Wi‑Fi にいない・電源が切れているときは、1時間後にまた試す）
- ログインしたときと、10〜21時の毎時5分に起動する。Mac の電源が切れていた日は、次に Mac を開いたときに動く

## 作業の手順（Claude Code がすること）
1. `series-instructions.md` と、対象のアプリの `AGENTS.md` を読む。指示はすべて守る（報告は日本語、実装済み・仮実装・未確認を分ける など）。
2. 前日からの持ち越し `~/Dev/.watashi-routine/pending.md` を読む。
3. ログを読む：`routine/run.sh` が取り出した `~/Dev/.watashi-routine/data/<日付>/<リポジトリ>/logs` を
   `swift run --package-path ~/Dev/watashi-no-kihon -q watashi-routine summarize <フォルダ>` で要約し、必要なら生のログも読む。
   記録のデータベース（`store`）は手元で読むだけ（本人の文章を含む）。
4. 探すもの（優先の順）：落ちた跡（前回が前面のまま終わっていた）・エラー・LLM の失敗や時間切れ・遅い所 → 使われ方から見える分かりにくさ（同じ操作のやり直し、開いてすぐ閉じる画面、使われない機能）→ 費用の無駄（不要な LLM の呼び出し）。
5. 1回の点検で直すのは **1つまで**（いちばん効くもの）。直すものがなければ PR は作らず、報告だけ書く。
   すでに開いている PR（`gh pr list`）と同じ内容はやらない。大きすぎるもの・本人の判断が要るもの（画面の構成を大きく変える、機能を足す・消す）は、PR にせず報告に「提案」として書く。
6. 直す：対象のリポジトリに未コミットの変更があるか、main 以外のブランチにいるときは触らない（本人の作業中。報告に書くだけ）。そうでなければ `git pull` で main を最新にし、`routine/<日付>-<短い英語>` のブランチを切る。終わったら main に戻しておく。直したらテストとシミュレータ向けビルドを通す。
   ログが足りなくて原因が分からないときは、ログを足す変更だけを PR にしてよい。
7. LLM（実際の API）を使うテスト・動作確認は、必ず `routine/with-llm-keys.sh <コマンド>` を通す。
   - 1日の上限は全アプリ合計で 3 USD（`routine/llm-spent.sh` で今日の額）。上限に近いと with-llm-keys.sh が止める（終了コード 3）。
   - 止められたら、そこで作業を止めて、残りを `pending.md` に書いて翌日に回す（PR は作らないか、未確認として作る）。
   - アプリをシミュレータで動かして確かめるときも with-llm-keys.sh の中で起動する（外で起動したアプリは LLM を呼べない）。
8. コミットし、`routine/push-branch.sh <リポジトリのフォルダ>` でブランチをプッシュして（`git push` は使えない）、PR を作る（`gh pr create`）。本文：何が起きていたか（ログの数字は件数・割合など要約だけ）、変えたこと、確認したこと・未確認のこと。
9. 動画を作る：`review-video/README.md` の方針で、そのPRのレビューの JSON を `~/Dev/.watashi-routine/videos/<リポジトリ>-<PR番号>.json` に書き、
   `cd ~/Dev/watashi-no-kihon/review-video && npx remotion render src/index.ts PRReview ~/Dev/.watashi-routine/videos/<同じ名前>.mp4 --props=<JSON>`。
   書き出したら静止画（`npx remotion still ... --frame=<n>`）を何枚か見て、文字のはみ出しや重なりがないか確かめる。
10. `routine/upload-video.sh <リポジトリのフォルダ> <PR番号> <mp4>` で動画用ブランチに置き、出た URL を `gh pr comment` で PR に貼る。
11. 報告を `~/Dev/.watashi-routine/reports/<日付>.md` に書く：点検したアプリとログの要約、作った PR と URL、提案、持ち越し、今日の LLM の費用。持ち越しは `pending.md` を書き直す。

## してはいけないこと
- main へのプッシュ、PR のマージ、リポジトリの設定の変更、ルールセットの変更（管理者は保護を通り抜けられるので、自分で守る）
- iPhone へのアプリのインストール・起動（本人が使っている最中かもしれない）
- キーを表示する・ファイルやログ・コミットに書く。`.env.local` を読むのは with-llm-keys.sh だけ
- PR・コメント・動画・コミットに、目標や予定の文章、体調・けが、地名、位置、ログの生の中身を載せる（リポジトリは公開）
- 1回で2つ以上の PR を作る。上限を超えて LLM を呼ぶ

## 置き場所
| もの | 場所 |
|---|---|
| 手順（この文書）・スクリプト | `watashi-no-kihon/review-routine.md`、`watashi-no-kihon/routine/` |
| 動画の雛形 | `watashi-no-kihon/review-video/` |
| 取り出したログ・記録 | `~/Dev/.watashi-routine/data/<日付>/`（どのリポジトリにも入れない） |
| 実行の記録・報告・持ち越し | `~/Dev/.watashi-routine/logs/`、`reports/`、`pending.md` |
| Mac での実 API テストの帳簿 | `~/Dev/.watashi-routine/llm/usage/` |
| launchd の設定 | `~/Library/LaunchAgents/local.watashi.routine.plist`（`routine/install.sh` で入れる） |
