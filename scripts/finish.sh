#!/bin/bash
# mise bootstrap の最後に動く。dotfilesで置いたCLIの一覧を読み直して入れ、残りの作業を案内する。
set -euo pipefail

cd "$HOME"
mise install
mise x sheldon -- sheldon lock

if [[ ! -s $HOME/.config/git/identity ]]; then
  echo "次の作業: Gitの名前とメールが未設定です。dotfilesのフォルダーで mise run git-identity を実行してください。"
fi
if [[ "$(uname)" == Darwin ]]; then
  echo "次の作業: DockとFinderに設定を反映するには、killall Dock Finder SystemUIServer を実行してください。"
fi
