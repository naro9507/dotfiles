#!/bin/bash
# dotfilesを置く前に、以前の install.zsh が作ったリンクを片付ける。
# 消すのは「リンク先のファイルがもう無いリンク」だけで、実ファイルには触らない。
set -euo pipefail

for name in .gitconfig .gitconfig_global .gitignore .gitignore_global \
  .zshenv_local .zshenv_secrets_local aliases.zsh zplug.zsh functions.zsh; do
  link="$HOME/$name"
  if [[ -L $link && ! -e $link ]]; then
    rm "$link"
    echo "古いリンクを削除: ~/$name"
  fi
done

# ~/.gitconfig が無いと、git config --global が共有の config/git/config に書き込んでしまう
if [[ ! -e $HOME/.gitconfig ]]; then
  touch "$HOME/.gitconfig"
fi

# ~/.gitconfig の名前とメールは、会社用の設定より優先されてしまう
if [[ ! -L $HOME/.gitconfig ]] && git config --file "$HOME/.gitconfig" --get-regexp '^user\.' >/dev/null; then
  echo "注意: ~/.gitconfig に user の設定があります。mise run git-identity で移し、~/.gitconfig からは消してください。"
fi
