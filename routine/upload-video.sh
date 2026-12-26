#!/bin/zsh
# PR の動画を、そのリポジトリの動画用ブランチ（review-videos）に置き、見られる URL を出す。
# 使い方: upload-video.sh <リポジトリのフォルダ> <PR番号> <mp4>
source "${0:A:h}/config.sh"
repo_dir="$1"; pr="$2"; video="$3"
[ -f "$video" ] || { echo "動画がない: $video" >&2; exit 1; }
cd "$repo_dir" || exit 1
slug=$(gh repo view --json nameWithOwner -q .nameWithOwner)
wt=$(mktemp -d)
if git ls-remote --exit-code --heads origin review-videos >/dev/null 2>&1; then
  git fetch -q origin review-videos && git worktree add -q "$wt" origin/review-videos && (cd "$wt" && git switch -q -C review-videos)
else
  git worktree add -q --detach "$wt" && (cd "$wt" && git switch -q --orphan review-videos && git rm -rqf . 2>/dev/null; true)
  printf '# review-videos\n\nPR のレビュー動画の置き場（定期点検が作る）。\n' > "$wt/README.md"
fi
cp "$video" "$wt/pr-$pr.mp4"
(cd "$wt" && git add -A && git commit -qm "PR #$pr の動画" && git push -q origin review-videos) || { git worktree remove --force "$wt"; exit 1; }
git worktree remove --force "$wt"
echo "https://github.com/$slug/blob/review-videos/pr-$pr.mp4"
