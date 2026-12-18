![A smiling robot wearing the Skydive emblem breaks free of its chains above the clouds](docs/assets/skydive-free.png)

<h1 align="center">Skydive Approve for Me</h1>

<p align="center">
  <strong>Let Skydive fly free.</strong><br>
  Step away from the keyboard. Skydive can keep working.
</p>

<p align="center">
  <strong>English</strong> · <a href="docs/README.zh-CN.md">简体中文</a> · <a href="docs/README.ja.md">日本語</a> · <a href="docs/README.ko.md">한국어</a> · <a href="docs/README.es.md">Español</a>
</p>

## What it does on macOS

- **Auto-click `Approve`.** The tool clicks once when two scans in a row find the same single enabled `Approve` button. It skips `Approve All` and ambiguous matches.
- **Auto-reply to floating labels.** When a new Skydive label appears anywhere on screen, the tool waits five seconds after the last text change. It then types a Chinese prompt meaning “I agree. Keep going until you’re done…” into Skydive and tries to send it once.

Run either feature or both. The timer keeps running if a label disappears. If you have a draft, the tool waits for an empty input box.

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
