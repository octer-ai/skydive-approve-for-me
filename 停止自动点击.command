#!/bin/zsh
cd -- "${0:A:h}" || exit 1
pid=$(cat SkyApprove.lock 2>/dev/null)
if [[ "$pid" == <-> && "$(ps -p "$pid" -o comm=)" == "$PWD/SkyApprove" ]]; then
    kill -TERM "$pid"
    echo "已停止 Skydive 自动点击。"
else
    echo "未发现本目录运行的 SkyApprove。"
fi
