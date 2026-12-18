#!/bin/zsh
# Exercise the real commands with idle test executables in an isolated directory.
set -eu
cd -- "${0:A:h:h}"
tmp=$(mktemp -d)
root="$tmp/Test Checkout"
mkdir -p "$root/scripts" "$tmp/bin"
cp Makefile "$root/"
cp scripts/control.zsh "$root/scripts/"
cp start-*.command "$root/"
cd "$root"
trap './scripts/control.zsh stop >/dev/null 2>&1 || true; cd /; /usr/bin/find "$tmp" -depth -delete' EXIT
cat > "$tmp/Idle.swift" <<'SWIFT'
import Foundation
let name = URL(fileURLWithPath:CommandLine.arguments[0]).lastPathComponent
try String(getpid()).write(toFile:name+".lock",atomically:true,encoding:.utf8)
sleep(40)
SWIFT
swiftc "$tmp/Idle.swift" -o SkyApprove
cp SkyApprove SkyHello
cat > "$tmp/bin/open" <<'STUB'
#!/bin/zsh
[[ "$1" == -a && "$2" == Terminal && -x "$3" ]] || exit 2
"$3" </dev/null >/dev/null 2>&1 &!
STUB
cat > "$tmp/bin/pgrep" <<'STUB'
#!/bin/zsh
exit 1
STUB
chmod +x "$tmp/bin/"*
export PATH="$tmp/bin:$PATH"
make -o all start
make status
pids=$(cat SkyApprove.lock SkyHello.lock)
make -o all start
[[ "$pids" == "$(cat SkyApprove.lock SkyHello.lock)" ]]
make stop-approve
./scripts/control.zsh status SkyHello
make stop
if make status >/dev/null 2>&1; then exit 1; fi
echo 'Controller checks passed.'
