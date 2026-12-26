#!/bin/zsh
# launchd に定期点検を登録する（やめるとき: install.sh --remove）
dst="$HOME/Library/LaunchAgents/local.watashi.routine.plist"
launchctl bootout "gui/$(id -u)/local.watashi.routine" 2>/dev/null
if [ "${1:-}" = "--remove" ]; then rm -f "$dst"; echo "外した"; exit 0; fi
mkdir -p "$HOME/Dev/.watashi-routine/logs" "$HOME/Library/LaunchAgents"
sed "s|HOME_DIR|$HOME|g" "${0:A:h}/local.watashi.routine.plist" > "$dst"
launchctl bootstrap "gui/$(id -u)" "$dst" && echo "登録した: $dst"
