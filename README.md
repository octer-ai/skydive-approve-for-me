# Skydive Approve for Me

**English** · [简体中文](docs/README.zh-CN.md) · [日本語](docs/README.ja.md) · [한국어](docs/README.ko.md) · [Español](docs/README.es.md)

Skydive Approve for Me automates two actions in Skydive on macOS. You can run either one or both.

1. **Click `Approve` automatically.** If two consecutive scans find just one enabled `Approve` button in Skydive and it’s the same button both times, the tool clicks it once. It skips `Approve All`.
2. **Reply to new floating labels automatically.** When a new Skydive label appears anywhere on screen, the tool waits for five seconds of unchanged text. It then types a Chinese consent prompt (“I agree. Keep working until you’re done…”) into Skydive and tries to send it once. If the label disappears, the timer keeps running. If you have a draft, the tool waits for an empty input box.

> [!WARNING]
> Neither tool evaluates the request. The [default Chinese reply](docs/usage.md#what-triggers-an-action) gives blanket consent to continue. Text recognition can make mistakes. Use only where unattended approval is appropriate.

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
