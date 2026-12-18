# Contributing

Bug reports and pull requests are welcome. Include your macOS version, the affected tool, what you expected and what happened. Remove private messages, account details and screenshots of sensitive work before posting.

## Test a change

Use a logged-in Mac with Xcode Command Line Tools. The tests open temporary windows and need Accessibility and Screen Recording permissions. They use simulated buttons, overlays and message receivers.

```sh
make
make test
```

Keep changes focused. For a new trigger or submission path, include tests for duplicate detection, draft protection and ambiguous targets. Keep the translated quick starts in sync when changing install commands.

See [operation and privacy](docs/usage.md) for the behavior that users rely on.
