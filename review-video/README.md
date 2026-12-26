# review-video

PR のレビュー結果を Remotion で動画にする（定期点検で使う。手でも使える）。

```sh
cd watashi-no-kihon/review-video && npm ci          # 初回だけ
npx remotion render src/index.ts PRReview out.mp4 --props=<レビューの JSON>
npx remotion studio src/index.ts                    # 例（examples/）を見ながら直す
```

## 方針
- コードは見せない。何が起きていたか・いつ何が変わるか・効果を、図で抽象化して説明する。変数名・関数名も出さない
- リポジトリは公開。目標や予定の文章・体調・地名・ログの生の中身は載せない
- 場面の型（`src/types.ts`）：title / problem（棒グラフ）/ cause（平易な言葉の段階）/ timeline（いつ何をするかの前後比較）/ findings（指摘と対応）/ effect（前後の数値）/ checks（確認済み・未確認）。diff・flow は残してあるが使わない
- 例：`examples/watashi-no-run-1.json`
