#!/bin/bash
# Gitの名前・メール・署名鍵を ~/.config/git/ に保存する。リポジトリには入らない。
# 会社用の値は「mise run git-identity work」で保存し、~/work/ の下でだけ使われる。
set -euo pipefail

target="${1:-identity}"
if [[ $target != identity && $target != work ]]; then
  echo "使い方: mise run git-identity [work]" >&2
  exit 1
fi

file="$HOME/.config/git/$target"
mkdir -p "$(dirname "$file")"

for key in name email signingkey; do
  current="$(git config --file "$file" "user.$key" 2>/dev/null || true)"
  read -r -p "user.$key [${current:-未設定}]: " value
  if [[ -n $value ]]; then
    git config --file "$file" "user.$key" "$value"
  fi
done
chmod 600 "$file"
echo "保存しました: $file"
