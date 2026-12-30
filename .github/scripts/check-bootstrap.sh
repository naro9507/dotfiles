#!/bin/bash
# 指定した用途(work か personal)で実際に導入し、設定どおりになったか確かめる。
set -euo pipefail

export MISE_ENV="$1"
repo="$PWD"

echo "::group::[$1] 変更内容"
mise bootstrap --dry-run
echo "::endgroup::"

echo "::group::[$1] 適用"
mise bootstrap --force-dotfiles
echo "::endgroup::"

echo "[$1] 設定どおりになったか"
mise dot status
mise bootstrap packages status --missing
mise bootstrap macos defaults status
(cd "$HOME" && mise ls --current && test -z "$(mise ls --current --missing --no-header)")

echo "[$1] 新しいシェルで動くか"
# shellcheck disable=SC2016 # zshの中で展開する
zsh -lic 'for c in aws delta fzf gh ghq gitleaks jq lazygit rg sheldon starship gcloud; do whence -p $c || exit 1; done; whence -w git-grep cd-gitroot; alias lzg'

echo "[$1] ツールの書き込みでリポジトリが汚れないか"
git config --global test.value 1
git -C "$repo" status --short
test -z "$(git -C "$repo" status --porcelain)"
