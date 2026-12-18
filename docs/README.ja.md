# Skydive Approve for Me

[English](../README.md) · [简体中文](README.zh-CN.md) · **日本語** · [한국어](README.ko.md) · [Español](README.es.md)

macOS 版 Skydive で 2 つの操作を自動化します。片方だけでも、両方同時でも使えます。

1. **`Approve` ボタンを自動でクリック。** Skydive で有効な `Approve` ボタンが 1 つだけあり、2 回連続で同じボタンを検出すると、1 回クリックします。`Approve All` や候補が複数ある場合はスキップします。
2. **新しいフローティングラベルが表示されたら、同意を伝えるプロンプトを自動で入力・送信。** Skydive が画面のどこかに新しいラベルを表示すると、最後の文字更新から 5 秒待ちます。その後、Skydive の入力欄に「同意します。完了するまで作業を続けてください」という趣旨の中国語の定型文を入力し、ラベルごとに 1 回だけ送信を試みます。ラベルが消えてもタイマーは動き続けます。下書きがある場合は入力欄が空になるまで待ちます。

> [!WARNING]
> ツールは依頼内容の妥当性を判断しません。[中国語の定型文](usage.md#what-triggers-an-action)は作業の続行に包括的に同意する内容です。誤認識も起こり得るため、無人で承認してよい環境でのみ使用してください。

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
