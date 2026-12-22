#!/usr/bin/env bash
# ЛК-10: непрерывный мониторинг с интервалом 60 секунд.
set -euo pipefail
LOG_FILE=/opt/monitor/logs/monitor.log
while true; do
  usage=$(df -P / | awk 'NR==2 {gsub(/%/, "", $5); print $5}')
  [[ "$usage" =~ ^[0-9]+$ ]] || { echo "Не удалось определить заполнение /" >&2; exit 1; }
  now=$(date '+%Y-%m-%d %H:%M:%S')
  printf '%s root_fs_usage=%s%%\n' "$now" "$usage" >> "$LOG_FILE"
  if (( usage > 80 )); then
    printf '%s WARNING: root filesystem usage above 80%% (%s%%)\n' "$now" "$usage" >> "$LOG_FILE"
  fi
  sleep 60
done
