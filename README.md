# dotfiles

macOSのアプリ、CLI、設定を[mise](https://mise.jdx.dev)でまとめて管理します。

## 新しいMacに入れる

```bash
curl https://mise.run | sh
```

```bash
git clone https://github.com/naro9507/dotfiles.git ~/dotfiles && cd ~/dotfiles
```

会社用なら`work`、私用なら`personal`を選びます。

```bash
echo 'env = ["work"]' > config/mise/miserc.local.toml
```

内容を確認してから適用します。初回だけ、用途を`MISE_ENV`でも渡します。

```bash
export MISE_ENV=work PATH="$HOME/.local/bin:$PATH" && mise trust && mise bootstrap --dry-run
```

```bash
mise bootstrap
```

コミットの署名とGitHubへの接続に使うSSH鍵がなければ作り、公開鍵をGitHubに登録します。

```bash
ssh-keygen -t ed25519 -f ~/.ssh/github_ed25519
```

Gitの名前、メール、署名鍵(`~/.ssh/github_ed25519.pub`)を設定します。値はリポジトリに入りません。

```bash
mise run git-identity
```

今までNixで使っていたMacは、先に[移行手順](docs/migration.md)を読んでください。

## ふだんの使い方

| やりたいこと | コマンド |
|---|---|
| 設定の変更を反映する | `mise bootstrap` |
| CLIを更新する | `mise upgrade` |
| アプリを更新する | `mise bootstrap packages upgrade` |
| VS Codeの拡張機能を入れる | `mise run vscode-extensions` |
| 宣言できないmacOS設定を適用する | `mise run macos-extra` |

- 一覧から外したアプリは自動では消えません。手で削除します。
- `~/work/`の下だけ別の名前とメールを使うときは、`mise run git-identity work`を実行します。
- 追加や変更の場所は[AGENTS.md](AGENTS.md)にあります。
