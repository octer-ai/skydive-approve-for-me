#!/bin/zsh
set -eu
cd -- "${0:A:h}"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
swiftc TestWindow.swift -o "$tmp/window"
"$tmp/window" &
fixture=$!
sleep 0.6
./ApproveProbe --watch "$fixture" > "$tmp/results" &
probe=$!
trap 'kill "$probe" 2>/dev/null || true; rm -rf "$tmp"' EXIT
wait "$fixture"
cat "$tmp/results"
grep -q 'AXButton .* AXPress 支持 · 已启用 是' "$tmp/results"
grep -q 'AXButton .* AXPress 支持 · 已启用 否' "$tmp/results"
grep -q '检出 0 个 Approve' "$tmp/results"
if grep -Eq '检出 [2-9] 个 Approve' "$tmp/results"; then exit 1; fi
echo '测试通过'
