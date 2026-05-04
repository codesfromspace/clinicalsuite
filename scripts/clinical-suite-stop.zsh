#!/bin/zsh
set -u

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SYNAPSE_ROOT="${SYNAPSE_ROOT:-/Users/jakub.hajny/Documents/Codex/2026-04-28/obsah-1-dokumentace-2-v-pisy}"
CLOCK_ROOT="${CLOCK_ROOT:-/Users/jakub.hajny/Documents/Codex/2026-04-29/vytvo-animaci-hodin-pro-ely-m}"

stop_pid_file() {
  local label="$1"
  local pid_file="$2"
  if [[ -f "$pid_file" ]]; then
    local pid
    pid="$(cat "$pid_file" 2>/dev/null || true)"
    if [[ -n "$pid" ]]; then
      kill "$pid" >/dev/null 2>&1 || true
      echo "Stopped $label PID $pid"
    fi
    rm -f "$pid_file"
  else
    echo "$label PID file not found"
  fi
}

if [[ -x "$SYNAPSE_ROOT/scripts/synapse-stop.zsh" ]]; then
  zsh "$SYNAPSE_ROOT/scripts/synapse-stop.zsh" || true
fi

stop_pid_file "PaperBrief" "$ROOT/.paperbrief.pid"

if [[ -x "$CLOCK_ROOT/scripts/therapy-clock-stop.zsh" ]]; then
  zsh "$CLOCK_ROOT/scripts/therapy-clock-stop.zsh" || true
fi

stop_pid_file "Clinical Suite" "$ROOT/.clinical-suite.pid"
