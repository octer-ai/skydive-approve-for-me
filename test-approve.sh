#!/bin/zsh
set -eu
cd -- "${0:A:h}"
tmp=$(mktemp -d)
trap 'unlink "$tmp/Fixture"; unlink "$tmp/Check"; rmdir "$tmp"' EXIT
swiftc -parse-as-library Tests/ApproveFixture.swift -o "$tmp/Fixture"
swiftc ProbeCore.swift ApproveAction.swift Tests/ApproveCheck.swift -o "$tmp/Check"
"$tmp/Check" "$tmp/Fixture"
