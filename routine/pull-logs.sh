#!/bin/zsh
# iPhone から各アプリのログ（Library/Logs/series）と記録のデータベースを取り出す。
# 使い方: pull-logs.sh <出力フォルダ>   1つも取り出せなければ終了コード 2（iPhone が見つからない）
source "${0:A:h}/config.sh"
out="$1"; mkdir -p "$out"
got=0
for pair in ${(s: :)APPS}; do
  repo="${pair%%:*}"; bundle="${pair##*:}"
  rm -rf "$out/$repo"; mkdir -p "$out/$repo"
  if xcrun devicectl device copy from --device "$IPHONE_UDID" --domain-type appDataContainer --domain-identifier "$bundle" \
       --source "Library/Logs/series" --destination "$out/$repo/logs" >/dev/null 2>&1; then
    got=1
  fi
  # 記録のデータベース（本人の文章を含む。手元で読むだけで、PR・動画・コミットには載せない）
  #（地図のタイルや経路のデータは大きいので取らない。データベースのファイルだけ）
  mkdir -p "$out/$repo/store"
  for f in default.store default.store-wal default.store-shm; do
    xcrun devicectl device copy from --device "$IPHONE_UDID" --domain-type appDataContainer --domain-identifier "$bundle" \
      --source "Library/Application Support/$f" --destination "$out/$repo/store/$f" >/dev/null 2>&1 && got=1
  done
done
[ $got -eq 1 ] || exit 2
