# Skydive Approve for Me

[English](../README.md) · **简体中文** · [日本語](README.ja.md) · [한국어](README.ko.md) · [Español](README.es.md)

在 macOS 上为 Skydive 自动执行两项操作，可单独开启，也可以一起使用。

1. **自动点击 `Approve` 按钮。** 连续两次检测到 Skydive 中只有一个可用的 `Approve` 按钮时，程序会点击一次。遇到 `Approve All` 或多个同名按钮会跳过。
2. **出现新悬浮标签时，自动输入并发送“同意”类提示词。** Skydive 在屏幕任意位置显示新标签后，程序会等文字停止变化 5 秒，再在 Skydive 输入框中填入以“同意，继续工作，直至完成”开头的预设提示词。每个新标签只尝试发送一次。标签提前消失仍会计时，输入框有草稿时会等到清空。

> [!WARNING]
> 程序不会判断请求内容，文字识别也可能出错。[默认回复](usage.md#what-triggers-an-action)表示同意继续执行相关操作。请只在适合无人值守授权的环境中使用。

## 让 Codex 安装

把下面这段话复制给 Mac 上的 Codex。

```text
请在这台 Mac 上安装 https://github.com/octer-ai/skydive-approve-for-me 。
克隆到 ~/Projects/skydive-approve-for-me，已有同源仓库就复用，保留本地修改。
检查 Skydive 和 Xcode 命令行工具。我需要开启自动批准和默认的同意回复。
执行 make start，再执行 make status。如果 macOS 需要我授权，请告诉我
要在哪个设置中允许哪个应用，等我授权后继续。验证两个进程都在运行，
不要触发真实审批或发送测试消息。最后告诉我如何停止。
```

## 手动安装

需要 Mac、Skydive 和 Xcode 命令行工具。缺少命令行工具时，先在终端执行 `xcode-select --install`。

```sh
git clone https://github.com/octer-ai/skydive-approve-for-me.git
cd skydive-approve-for-me
make start
```

在**系统设置 → 隐私与安全性**中，为终端开启**辅助功能**。识别标注还需要**屏幕录制**权限。如果系统提示重启终端，重开后回到项目目录再次执行 `make start`。

| 在项目目录操作 | 命令 |
| --- | --- |
| 单独启动 | `make start-approve` 或 `make start-reply` |
| 查看两个进程 | `make status` |
| 停止一个或全部 | `make stop-approve`、`make stop-reply` 或 `make stop` |

运行时请保留终端窗口。不会设置开机自启。只想检测按钮可执行 `make && ./ApproveProbe Skydive`。

[工作原理和隐私](usage.md) · [参与贡献](../CONTRIBUTING.md) · [MIT 许可证](../LICENSE)
