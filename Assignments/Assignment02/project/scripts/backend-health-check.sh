#!/bin/bash

LOG_FILE="/var/log/backend-health.log"

BACKENDS=(
    "web-1:10.0.10.62"
    "web-2:10.0.10.232"
    "web-3:10.0.10.29"
)

check_backends() {
    for backend in "${BACKENDS[@]}"; do
        name="${backend%%:*}"
        ip="${backend#*:}"

        if curl -fsS --max-time 5 "http://${ip}/" >/dev/null 2>&1; then
            echo "$(date '+%Y-%m-%d %H:%M:%S') ${name} ${ip} HEALTHY" |
                sudo tee -a "$LOG_FILE" >/dev/null
        else
            echo "$(date '+%Y-%m-%d %H:%M:%S') ALERT: ${name} ${ip} FAILED" |
                sudo tee -a "$LOG_FILE" >/dev/null
        fi
    done
}

if [[ "${1:-}" == "--once" ]]; then
    check_backends
    exit 0
fi

while true; do
    check_backends
    sleep 30
done
