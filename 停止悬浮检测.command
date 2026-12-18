#!/bin/zsh
cd -- "${0:A:h}" || exit 1
pid=$(cat SkyHello.lock 2>/dev/null)
if [[ "$pid" == <-> && "$(ps -p "$pid" -o comm=)" == "$PWD/SkyHello" ]]; then
    kill -TERM "$pid"
    echo "已停止悬浮消息检测。"
else
    echo "未发现本目录运行的 SkyHello。"
fi
