#!/bin/bash
# Nixで管理していたMacを、miseの管理へ移す。使い方は docs/migration.md を参照。
# 上書きや更新の前に、今の設定を ~/dotfiles-backup/ へ保存する。Nix本体は消さない。
set -euo pipefail

repo="$HOME/dotfiles"
profile="${1:-}"
branch="${DOTFILES_BRANCH:-master}"

if [[ $profile != work && $profile != personal ]]; then
  echo "使い方: migrate-from-nix.sh work|personal" >&2
  exit 1
fi

say() { printf '\n== %s\n' "$1"; }
ask() {
  local answer
  read -r -p "$1 [y/N]: " answer </dev/tty
  [[ $answer == y || $answer == Y ]]
}

cd "$repo"

say "1/5 今の設定を保存する"
backup="$HOME/dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$backup"
chmod 700 "$HOME/dotfiles-backup" "$backup"
for file in .gitconfig .zshrc .zshenv .zshenv_local .zshenv_secrets_local aliases.zsh functions.zsh; do
  if [[ -e $HOME/$file ]]; then cp -L "$HOME/$file" "$backup/$file"; fi
done
if [[ -e setting/vscode/settings.json ]]; then cp setting/vscode/settings.json "$backup/vscode-settings.json"; fi
git diff HEAD >"$backup/uncommitted.patch"
echo "保存先: $backup"

say "2/5 リポジトリを更新する"
if ! git diff --quiet HEAD; then
  # git add -N だけしたファイルがあると stash が失敗するので、追跡中の変更を先にステージする
  git add -u
  git stash push -m "miseへ移行する前の変更"
  echo "コミットしていない変更は git stash に退避しました。"
fi
git fetch origin "$branch"
git checkout -q "$branch"
git merge --ff-only "origin/$branch"

say "3/5 名前や秘密の値を、リポジトリの外へ移す"
for file in .zshenv_local .zshenv_secrets_local; do
  if [[ -L $HOME/$file && -e $backup/$file ]]; then
    rm "$HOME/$file"
    cp "$backup/$file" "$HOME/$file"
    chmod 600 "$HOME/$file"
  fi
done
identity="$HOME/.config/git/identity"
if [[ ! -s $identity && -e $backup/.gitconfig ]]; then
  mkdir -p "$(dirname "$identity")"
  for key in name email signingkey; do
    value="$(git config --file "$backup/.gitconfig" "user.$key" || true)"
    if [[ -n $value ]]; then git config --file "$identity" "user.$key" "$value"; fi
  done
  chmod 600 "$identity"
fi
# GitHubの認証など、ツールが書き込んだ設定を新しい ~/.gitconfig へ引き継ぐ
if [[ -L $HOME/.gitconfig && -e $backup/.gitconfig ]]; then
  rm "$HOME/.gitconfig"
  touch "$HOME/.gitconfig"
  while IFS= read -r -d '' entry; do
    key="${entry%%$'\n'*}"
    value="${entry#*$'\n'}"
    case $key in user.* | core.excludesfile) continue ;; esac
    if shared="$(git config --file config/git/config --get-all "$key")" &&
      [[ $'\n'"$shared"$'\n' == *$'\n'"$value"$'\n'* ]]; then
      continue
    fi
    git config --file "$HOME/.gitconfig" --add "$key" "$value"
  done < <(git config --file "$backup/.gitconfig" --list -z)
fi

say "4/5 miseで適用する"
export PATH="$HOME/.local/bin:$PATH"
if [[ ! -x $HOME/.local/bin/mise ]]; then
  curl -fsSL https://mise.run | sh
fi
printf 'env = ["%s"]\n' "$profile" >config/mise/miserc.local.toml
export MISE_ENV="$profile"
mise trust --quiet "$repo"
# GitHubからのダウンロード回数の制限を避ける
if token="$(gh auth token 2>/dev/null)"; then export GITHUB_TOKEN="$token"; fi
mise bootstrap --force-dotfiles --dry-run | tee "$backup/dry-run.txt"
echo
echo "上の内容を適用します。置き換えるファイルは ~/.local/state/mise/dotfiles-backups/ に残ります。"
echo "Claude、ChatGPT、VS Codeのアプリは先に終了してください。"
if ! ask "適用しますか?"; then
  echo "適用していません。もう一度このスクリプトを実行すると続けられます。"
  exit 1
fi
MISE_YES=1 mise bootstrap --force-dotfiles

say "5/5 使わなくなったアプリを消す"
echo "1つずつ確認します。設定データは残します。"
for cask in discord spotify firefox wave notion wezterm dbeaver-community insomnia monitorcontrol google-drive google-japanese-ime; do
  if ! brew list --cask "$cask" >/dev/null 2>&1; then continue; fi
  note=""
  case $cask in
    google-drive) note="(同期が終わっているか確認してください)" ;;
    google-japanese-ime) note="(先にシステム設定でmacOS標準の日本語入力を追加してください)" ;;
    wezterm)
      if [[ ${TERM_PROGRAM:-} == WezTerm ]]; then
        echo "wezterm は使用中なので残します。"
        continue
      fi
      ;;
  esac
  if ask "$cask を消しますか?$note"; then brew uninstall --cask "$cask" || echo "$cask は消せませんでした。"; fi
done

say "完了"
echo "新しいターミナルを開いて確認してください。Nixの撤去は、数日使ってから docs/migration.md の手順で行います。"
