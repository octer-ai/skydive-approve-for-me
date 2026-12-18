# Skydive Approve for Me

[English](../README.md) · [简体中文](README.zh-CN.md) · **日本語** · [한국어](README.ko.md) · [Español](README.es.md)

Skydive で使える、Swift 製の macOS ツールです。2 つの機能を個別に起動できます。

- **自動承認** — 有効な `Approve` ボタンが 1 つだけあることを 2 回連続で確認してからクリックします。`Approve All` や複数の候補はスキップします。
- **自動返信** — Skydive のオーバーレイ全体から新しい文字注釈を検出します。最後の文字更新から 5 秒後に、注釈がすでに消えていても定型文の送信を 1 回試みます。下書きがある場合は入力欄が空になるまで待ちます。

> [!WARNING]
> ツールは依頼内容の妥当性を判断しません。[中国語の定型文](../SkyHello.swift)は作業の続行に包括的に同意する内容です。誤認識も起こり得るため、無人で承認してよい環境でのみ使用してください。

## Codex でインストール

Mac の Codex に次の指示を貼り付けてください。

```text
この Mac に https://github.com/octer-ai/skydive-approve-for-me をインストールしてください。
~/Projects/skydive-approve-for-me にクローンするか、同じリポジトリがあれば再利用し、
ローカルの変更は残してください。Skydive と Xcode コマンドラインツールを確認してください。
自動承認と既定の同意メッセージによる自動返信の両方を有効にします。
make start、make status の順に実行してください。macOS の許可が必要なら対象アプリと
設定項目を教え、私が許可してから再開してください。実際の承認や送信を行わずに
両プロセスの起動を確認し、停止方法を教えてください。
```

## 手動インストール

Skydive と Xcode コマンドラインツールが入った Mac でターミナルを開きます。ツールがなければ先に `xcode-select --install` を実行します。

```sh
git clone https://github.com/octer-ai/skydive-approve-for-me.git
cd skydive-approve-for-me
make start
```

**システム設定 → プライバシーとセキュリティ** でターミナルに **アクセシビリティ** を許可します。注釈の認識には **画面収録** も必要です。再起動を求められたらターミナルを開き直し、プロジェクト内で `make start` を再実行します。

| 操作 | コマンド |
| --- | --- |
| 個別に起動 | `make start-approve` または `make start-reply` |
| 状態を確認 | `make status` |
| 個別または両方を停止 | `make stop-approve`、`make stop-reply`、`make stop` |

実行中はターミナルを開いたままにしてください。ログイン時の自動起動はありません。読み取り専用の確認には `make && ./ApproveProbe Skydive` を使います。

[動作とプライバシー](usage.md) · [貢献ガイド](../CONTRIBUTING.md) · [MIT ライセンス](../LICENSE)
