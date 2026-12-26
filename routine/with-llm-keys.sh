#!/bin/zsh
# 実際の LLM を呼ぶコマンドを、1日の上限の内側でだけ動かす。
# 使い方: with-llm-keys.sh <コマンド...>
#   - 今日の費用が上限（DAILY_LLM_LIMIT_USD）から 0.3 USD を引いた額以上なら動かさず、終了コード 3
#   - キーは .env.local から環境変数で渡すだけ（表示しない）。シミュレータのアプリには SIMCTL_CHILD_ で渡す
#   - Mac でのテストの利用は帳簿（$ROUTINE_DIR/llm）に書く（SERIES_CONTAINER_DIR）
#   - 終わったらシミュレータのキーチェーンを空にする（このスクリプトの外でアプリが LLM を呼ばないように）
source "${0:A:h}/config.sh"
spent=$("${0:A:h}/llm-spent.sh" 2>/dev/null || echo 0)
if [ "$(echo "$spent >= $DAILY_LLM_LIMIT_USD - 0.3" | bc -l)" = "1" ]; then
  echo "今日の LLM の費用が上限に近い（${spent} USD / ${DAILY_LLM_LIMIT_USD} USD）。翌日に回す" >&2
  exit 3
fi
envfile="$HOME/Dev/watashi-no-run/.env.local"
[ -f "$envfile" ] || { echo ".env.local がない" >&2; exit 4; }
set -a; source "$envfile"; set +a
export RUN_LIVE=1 WATASHI_LIVE=1
export DEV_ANTHROPIC_API_KEY="${ANTHROPIC_API_KEY:-}" DEV_OPENAI_API_KEY="${OPENAI_API_KEY:-}"
export SIMCTL_CHILD_DEV_ANTHROPIC_API_KEY="$DEV_ANTHROPIC_API_KEY" SIMCTL_CHILD_DEV_OPENAI_API_KEY="$DEV_OPENAI_API_KEY"
export SERIES_CONTAINER_DIR="$ROUTINE_DIR/llm"
mkdir -p "$SERIES_CONTAINER_DIR"
"$@"; rc=$?
xcrun simctl keychain "$SIM_UDID" reset >/dev/null 2>&1
echo "今日の LLM の費用: $("${0:A:h}/llm-spent.sh" 2>/dev/null) USD / ${DAILY_LLM_LIMIT_USD} USD" >&2
exit $rc
