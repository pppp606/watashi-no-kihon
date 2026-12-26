#!/bin/zsh
# 今日（または指定日）の LLM の費用（USD）を出す。点検の帳簿（Mac での実 API テスト）とシミュレータの記録の合計
source "${0:A:h}/config.sh"
cd "$KIHON" && swift run -q watashi-routine spent "$@"
