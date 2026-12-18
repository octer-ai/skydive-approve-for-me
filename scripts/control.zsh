#!/bin/zsh
# Run in Terminal so closing the Codex session does not kill the workers.
set -eu
cd -P -- "${0:A:h:h}"
action=${1:-status}
workers=(SkyApprove SkyHello)
if (( $# > 1 )); then
    case "$2" in
        SkyApprove|SkyHello) workers=("$2") ;;
        *) exit 2 ;;
    esac
fi

worker_pid() {
    local pid
    [[ -r "$1.lock" ]] || return 1
    pid=$(<"$1.lock")
    [[ "$pid" == <-> && "$pid" -gt 1 ]] || return 1
    [[ "$(ps -ww -p "$pid" -o comm= 2>/dev/null)" == "$PWD/$1" ]] || return 1
    print -r -- "$pid"
}

worker_status() {
    local pid
    if pid=$(worker_pid "$1"); then
        print "$1 running (PID $pid)"
    else
        print "$1 stopped in this checkout"
        return 1
    fi
}

case "$action" in
    start)
        for worker in "${workers[@]}"; do
            [[ -x "./$worker" ]] || { print -u2 "Build $worker first with make."; exit 1; }
            if ! worker_pid "$worker" >/dev/null && pgrep -u "$(id -u)" -x "$worker" >/dev/null; then
                print -u2 "$worker is already running outside this checkout. No new workers started."
                exit 1
            fi
        done
        for worker in "${workers[@]}"; do
            if worker_pid "$worker" >/dev/null; then continue; fi
            case "$worker" in
                SkyApprove) open -a Terminal "$PWD/start-approve.command" ;;
                SkyHello) open -a Terminal "$PWD/start-reply.command" ;;
            esac
        done
        for i in {1..40}; do
            ready=1
            for worker in "${workers[@]}"; do
                worker_pid "$worker" >/dev/null || ready=0
            done
            if (( ready )); then break; fi
            sleep 0.25
        done
        ;;
    stop)
        for worker in "${workers[@]}"; do
            if pid=$(worker_pid "$worker"); then
                kill -TERM "$pid"
                for i in {1..20}; do
                    worker_pid "$worker" >/dev/null || break
                    sleep 0.1
                done
                if worker_pid "$worker" >/dev/null; then
                    print -u2 "$worker did not stop."
                    exit 1
                fi
            fi
            print "$worker stopped in this checkout"
        done
        exit 0
        ;;
    status) ;;
    *) print -u2 "Usage: $0 start|stop|status [SkyApprove|SkyHello]"; exit 2 ;;
esac

result=0
for worker in "${workers[@]}"; do
    worker_status "$worker" || result=1
done
if (( result )) && [[ "$action" == start ]]; then
    print -u2 'Check Terminal and macOS Privacy & Security. Run make stop to stop any worker that started.'
fi
exit "$result"
