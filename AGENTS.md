# dotfiles

miseで管理する個人用のdotfiles。**公開リポジトリ**なので、会社名、社内ツール名、メールアドレス、秘密の値を書かない。

## 変更する場所

| 変えたいもの | ファイル |
|---|---|
| 共通のアプリ、dotfilesの配置、macOS設定 | `mise.toml` |
| 会社用、私用のアプリ | `mise.work.toml`、`mise.personal.toml` |
| CLI | `config/mise/config.toml`(会社用は`config.work.toml`) |
| エージェントの共通ルール | `agents/AGENTS.md` |
| skills | `agents/skills/<名前>/SKILL.md`と、`mise.toml`のリンク2行 |
| MCP | `agents/claude/mcp.json`、`agents/codex/mcp.toml` |

このMacだけの設定は、`mise.work.local.toml`のような`*.local.toml`に書く(Git対象外)。

## 確認

- `mise run lint`: シェル、CI、秘密の混入
- `mise bootstrap --dry-run`: 適用される内容
- `mise bootstrap`は実際のMacを変更する。頼まれていないときは`--dry-run`だけにする。
