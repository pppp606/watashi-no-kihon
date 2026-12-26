# 定期点検の設定（ほかのスクリプトから読む）。秘密の情報は置かない
export KIHON="$HOME/Dev/watashi-no-kihon"
export ROUTINE_DIR="$HOME/Dev/.watashi-routine"        # 取り出したログ・帳簿・報告の置き場（どのリポジトリにも入れない）
# 端末の識別子は公開しない。~/Dev/.watashi-routine/config.local.sh に IPHONE_UDID と SIM_UDID を書く
[ -f "$ROUTINE_DIR/config.local.sh" ] && source "$ROUTINE_DIR/config.local.sh"
: "${IPHONE_UDID:?~/Dev/.watashi-routine/config.local.sh に IPHONE_UDID を書く}"
: "${SIM_UDID:?~/Dev/.watashi-routine/config.local.sh に SIM_UDID を書く}"
export DAILY_LLM_LIMIT_USD="${DAILY_LLM_LIMIT_USD:-3}"                          # 全アプリ合計で1日の上限。超えたら翌日に回す
export START_HOUR="10"                                  # この時刻より前には始めない
export MAX_ATTEMPTS="3"                                 # 1日に試す回数の上限（失敗したときの繰り返し）
# アプリ：リポジトリのフォルダ名 バンドルID
export APPS="watashi-no-run:local.watashi.run watashi-no-yama:local.watashi.yama watashi-no-api:local.watashi.api"
export PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
