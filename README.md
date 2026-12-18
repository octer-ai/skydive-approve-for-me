# Skydive Approve for Me

**English** · [简体中文](docs/README.zh-CN.md) · [日本語](docs/README.ja.md) · [한국어](docs/README.ko.md) · [Español](docs/README.es.md)

Two independent macOS tools for Skydive, written in Swift.

- **Auto-approve** clicks a single enabled `Approve` button after two matching scans. It skips `Approve All` and ambiguous matches.
- **Auto-reply** detects new text annotations anywhere on Skydive’s overlay. After five seconds without a text change, it attempts one preset reply to Skydive, even if the annotation has disappeared. It waits for an empty input field.

> [!WARNING]
> Neither tool evaluates the request. The [default Chinese reply](SkyHello.swift) gives blanket consent to continue. Text recognition can make mistakes. Use only where unattended approval is appropriate.

## Install with Codex

Copy this prompt into Codex on your Mac.

```text
Install https://github.com/octer-ai/skydive-approve-for-me on this Mac.
Clone it into ~/Projects/skydive-approve-for-me or reuse a matching checkout.
Preserve local changes. Check for Skydive and Xcode Command Line Tools.
I want both auto-approval and the default consent reply. Run make start,
then make status. If macOS needs my permission, tell me which app and
setting to enable, then resume after I grant it. Verify both processes
without triggering a real approval or message. Show me how to stop them.
```

## Install manually

On a Mac with Skydive and Xcode Command Line Tools, open Terminal. If the tools are missing, run `xcode-select --install` first.

```sh
git clone https://github.com/octer-ai/skydive-approve-for-me.git
cd skydive-approve-for-me
make start
```

In **System Settings → Privacy & Security**, allow Terminal under **Accessibility** and, for overlay recognition, **Screen Recording**. Reopen Terminal if prompted and run `make start` again from the project folder.

| Run in the project folder | Command |
| --- | --- |
| Start just one tool | `make start-approve` or `make start-reply` |
| Check both processes | `make status` |
| Stop one or both | `make stop-approve`, `make stop-reply`, or `make stop` |

Keep the worker windows open. Nothing runs at login. For a read-only check, run `make && ./ApproveProbe Skydive`.

[How it works & privacy](docs/usage.md) · [Contributing](CONTRIBUTING.md) · [MIT License](LICENSE)
