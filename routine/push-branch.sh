#!/bin/zsh
# 点検のブランチをプッシュする（main・既定のブランチは断る）。使い方: push-branch.sh <リポジトリのフォルダ>
cd "$1" || exit 1
b=$(git branch --show-current)
case "$b" in
  routine/*) git push -q -u origin "$b" && echo "プッシュした: $b" ;;
  *) echo "routine/ で始まるブランチだけプッシュできる（いまは $b）" >&2; exit 1 ;;
esac
