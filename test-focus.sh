#!/bin/zsh
set -eu
cd -- "${0:A:h}"
tmp=$(mktemp -d)
trap 'for name in Fixture Check; do if [[ -e "$tmp/$name" ]]; then unlink "$tmp/$name"; fi; done; rmdir "$tmp"' EXIT
swiftc -parse-as-library Tests/Fixture.swift -o "$tmp/Fixture"
swiftc SkyHello.swift Tests/FocusCheck.swift -o "$tmp/Check"
"$tmp/Check" "$tmp/Fixture"
