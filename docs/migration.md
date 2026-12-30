# NixからmiseへのMacの移行

移行が終わるまで、**古いコミットのまま`darwin-rebuild switch`を実行しないでください**。一覧にないアプリが設定ごと消えます。

## 1. 手元の値を退避する

`~/.gitconfig`はリポジトリへのリンクなので、変更が残っていると`git pull`が止まります。

```bash
cd ~/dotfiles && mkdir -p ~/dotfiles-backup && cp .gitconfig .zshenv_local .zshenv_secrets_local setting/vscode/settings.json ~/dotfiles-backup/
```

```bash
git status --short
```

ほかにも残したい変更があれば、同じ場所へコピーします。コピーできたら、変更を退避して更新します。ここから手順3が終わるまで、新しく開いたターミナルにはエイリアスなどの設定が入りません。

```bash
git stash && git pull
```

`.zshenv_local`と`.zshenv_secrets_local`に値を書いていた場合は、リンクを外して実ファイルに戻します。

```bash
rm -f ~/.zshenv_local ~/.zshenv_secrets_local && cp ~/dotfiles-backup/.zshenv_* ~/
```

DBeaverの接続設定が必要なら、ここで書き出しておきます。

## 2. Nixの自動削除を止める

`cleanup`を`none`に変えてあるので、一度だけ適用します。

```bash
sudo darwin-rebuild switch --flake ~/dotfiles/nix#default --impure
```

終わったら、アプリが残っていることを確認します。

## 3. miseで適用する

[README](../README.md)の手順で適用します。次のように止まったときは、内容を見て選びます。

- `~/.config/mise`や`~/.codex/AGENTS.md`がすでにある: `mise bootstrap --force-dotfiles`で置き換えます。元のファイルは`~/.local/state/mise/dotfiles-backups/`に残ります。
- Claudeのアプリは、適用の前に終了しておきます。設定ファイルの同時書き込みを避けるためです。

`~/.claude/settings.json`には、まだ値がない項目だけを足します。すでに`permissions.deny`がある場合は変わらないので、`~/.ssh`と`~/.aws`の拒否ルールを手で足してください。

Karabinerの設定は、今のMacから取り込みます。

```bash
cd ~/dotfiles && mise dot add --path mise.toml --source config/karabiner ~/.config/karabiner
```

## 4. 動作を確認してからNixを消す

新しいターミナルで`which -a git fzf delta`などを実行し、miseかHomebrewのものが先に出ることを確認します。問題がなければ、Nixを撤去します。このとき`nix/`フォルダーも消します。
