# NixからmiseへのMacの移行

**`darwin-rebuild switch`は実行しないでください**。古い設定のまま実行すると、一覧にないアプリが設定ごと消えます。移行には必要ありません。

## 1. 移行スクリプトを実行する

WezTerm以外のターミナル(macOS標準のターミナルなど)で実行します。最後の`personal`は、会社のMacでは`work`に変えます。

```bash
cd ~/dotfiles && git fetch origin && git show origin/master:scripts/migrate-from-nix.sh > /tmp/migrate.sh && bash /tmp/migrate.sh personal
```

スクリプトは次の順に進みます。

1. 今の設定を`~/dotfiles-backup/`へ保存する
2. コミットしていない変更を`git stash`に退避して、リポジトリを更新する
3. Gitの名前、メール、署名鍵などを、リポジトリの外のファイルへ移す
4. 変更内容を表示し、確認してから適用する
5. 使わなくなったアプリを、1つずつ確認しながら消す

DBeaverの接続設定が必要なら、消す前に書き出してください。

## 2. 手で行うこと

- `~/.claude/settings.json`に`permissions.deny`がすでにある場合は、`Read(~/.ssh/**)`と`Read(~/.aws/**)`を足します。今のルールを消さないよう、自動では変えません。
- Karabinerの設定を、今のMacから取り込みます。

```bash
cd ~/dotfiles && mise dot add --path mise.toml --source config/karabiner ~/.config/karabiner
```

## 3. 数日使ってからNixを撤去する

新しいターミナルで、miseかHomebrewのコマンドが先に出ることを確認します。

```bash
which -a git fzf delta gh jq
```

問題がなければ、nix-darwin、Nix本体の順に消します。

```bash
sudo nix --extra-experimental-features "nix-command flakes" run nix-darwin#darwin-uninstaller
```

```bash
/nix/nix-installer uninstall
```

最後に、このリポジトリの`nix/`フォルダーを消します。

## 元に戻すとき

設定ファイルは`~/dotfiles-backup/`と`~/.local/state/mise/dotfiles-backups/`に残っています。Nixを撤去するまでは、以前のCLIもそのまま残ります。
