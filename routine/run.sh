#!/bin/zsh
# 定期点検の入口。launchd がログイン時と毎時起動する。条件がそろえば1日1回、Claude Code に点検させる。
# 手で動かすとき: run.sh --now（時刻の条件だけ飛ばす）／ run.sh --check（条件とログの取り出しだけ確かめ、Claude Code は起動しない）
source "${0:A:h}/config.sh"
today=$(date +%F)
mkdir -p "$ROUTINE_DIR"/{logs,data,reports,llm,stamps,videos}
log="$ROUTINE_DIR/logs/$today.log"
say() { echo "[$(date +%T)] $*" >> "$log"; }

mode="${1:-}"
[ "$mode" = "--now" ] || [ "$mode" = "--check" ] || [ "$(date +%H)" -ge "$START_HOUR" ] || exit 0
[ -f "$ROUTINE_DIR/stamps/$today" ] && exit 0
attempts_file="$ROUTINE_DIR/stamps/$today.attempts"
attempts=$(cat "$attempts_file" 2>/dev/null || echo 0)
[ "$attempts" -ge "$MAX_ATTEMPTS" ] && exit 0
mkdir "$ROUTINE_DIR/lock" 2>/dev/null || exit 0
trap 'rmdir "$ROUTINE_DIR/lock" 2>/dev/null' EXIT

if ! "${0:A:h}/pull-logs.sh" "$ROUTINE_DIR/data/$today"; then
  say "iPhone からログを取り出せない（同じ Wi‑Fi にいない・電源が切れている など）。1時間後にまた試す"
  exit 0
fi
if [ "$mode" = "--check" ]; then
  echo "条件はそろっている（今日の試行 ${attempts}回、ログ: $ROUTINE_DIR/data/$today）。Claude Code は起動しない"
  exit 0
fi
echo $((attempts + 1)) > "$attempts_file"
say "点検を始める（${attempts}回目の失敗のあと）"
# シミュレータのキーを空にしておく（LLM は with-llm-keys.sh の中でだけ呼べるように）
xcrun simctl keychain "$SIM_UDID" reset >/dev/null 2>&1

cd "$HOME/Dev" || exit 1
prompt=$(sed "s/TODAY/$today/g" "${0:A:h}/prompt.txt")
claude -p "$prompt" \
  --add-dir "$HOME/Dev/watashi-no-kihon" "$HOME/Dev/watashi-no-run" "$HOME/Dev/watashi-no-yama" "$HOME/Dev/watashi-no-api" "$ROUTINE_DIR" \
  --permission-mode dontAsk \
  --allowedTools "Read" "Edit" "Write" "Glob" "Grep" "Agent" "TodoWrite" \
    "Bash(git:*)" "Bash(gh pr:*)" "Bash(gh repo view:*)" "Bash(xcodebuild:*)" "Bash(xcodegen:*)" "Bash(xcrun simctl:*)" \
    "Bash(swift:*)" "Bash(npx remotion:*)" "Bash(npm ci:*)" "Bash(python3:*)" "Bash(sqlite3:*)" "Bash(jq:*)" \
    "Bash(ls:*)" "Bash(cat:*)" "Bash(head:*)" "Bash(tail:*)" "Bash(wc:*)" "Bash(grep:*)" "Bash(find:*)" "Bash(sed:*)" "Bash(sort:*)" \
    "Bash(mkdir:*)" "Bash(cp:*)" "Bash(mv:*)" "Bash(date:*)" "Bash(cd:*)" \
    "Bash($KIHON/routine/with-llm-keys.sh:*)" "Bash($KIHON/routine/llm-spent.sh:*)" "Bash($KIHON/routine/upload-video.sh:*)" "Bash($KIHON/routine/push-branch.sh:*)" \
  --disallowedTools "Bash(git push:*)" "Bash(gh pr merge:*)" \
    "Bash(gh api:*)" "Bash(gh repo edit:*)" "Bash(xcrun devicectl:*)" \
  >> "$log" 2>&1
rc=$?
if [ $rc -eq 0 ]; then
  touch "$ROUTINE_DIR/stamps/$today"
  say "点検を終えた"
  osascript -e "display notification \"報告: ~/Dev/.watashi-routine/reports/$today.md\" with title \"私の〇〇の定期点検\"" 2>/dev/null
else
  say "Claude Code が終了コード $rc で止まった。次の時間にまた試す"
fi
