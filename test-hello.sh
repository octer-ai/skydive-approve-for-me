#!/bin/zsh
set -eu
cd -- "${0:A:h}"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
swiftc -parse-as-library Tests/Fixture.swift -o "$tmp/Fixture"
swiftc SkyHello.swift Tests/Check.swift -o "$tmp/Check"
"$tmp/Check" "$tmp/Fixture"
