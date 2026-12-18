#!/bin/zsh
cd -- "${0:A:h}" || exit 1
pid=$(cat SkyHello.lock 2>/dev/null)
if [[ "$pid" == <-> && "$(ps -p "$pid" -o comm=)" == "$PWD/SkyHello" ]]; then
    kill -TERM "$pid"
    echo "Stopped overlay detection."
else
    echo "SkyHello is not running in this checkout."
fi
