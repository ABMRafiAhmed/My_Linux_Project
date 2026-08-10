#!/usr/bin/env bash
set -euo pipefail
TARGET_DIR="/tmp/sys_logs"
mkdir -p "$TARGET_DIR"
date -u +"%Y-%m-%d %H:%M:%S" > "$TARGET_DIR/current_time.log"
uptime >> "$TARGET_DIR/uptime_history.log"
echo "Log collection executed successfully."
