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
grep -q 'AXButton .* AXPress supported · Enabled yes' "$tmp/results"
grep -q 'AXButton .* AXPress supported · Enabled no' "$tmp/results"
grep -q 'Approve matches 0' "$tmp/results"
if grep -Eq 'Approve matches ([2-9]|[1-9][0-9]+)' "$tmp/results"; then exit 1; fi
echo 'Test passed'
