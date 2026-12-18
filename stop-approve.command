#!/bin/zsh
cd -- "${0:A:h}" || exit 1
pid=$(cat SkyApprove.lock 2>/dev/null)
if [[ "$pid" == <-> && "$(ps -p "$pid" -o comm=)" == "$PWD/SkyApprove" ]]; then
    kill -TERM "$pid"
    echo "Stopped Skydive auto-approval."
else
    echo "SkyApprove is not running in this checkout."
fi
