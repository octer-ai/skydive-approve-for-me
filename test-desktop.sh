#!/bin/zsh
set -eu
cd -- "${0:A:h}"
tmp=$(mktemp -d)
trap 'for name in Fixture Check Receiver; do if [[ -e "$tmp/$name" ]]; then unlink "$tmp/$name"; fi; done; rmdir "$tmp"' EXIT
swiftc -parse-as-library Tests/DesktopFixture.swift -o "$tmp/Fixture"
swiftc -parse-as-library Tests/Fixture.swift -o "$tmp/Receiver"
swiftc -O SkyHello.swift DesktopMessages.swift Tests/DesktopCheck.swift -o "$tmp/Check"
"$tmp/Check" "$tmp/Fixture" "$tmp/Receiver"
