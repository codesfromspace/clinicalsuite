#!/bin/zsh
set -u

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SYNAPSE_ROOT="${SYNAPSE_ROOT:-/Users/jakub.hajny/Documents/Codex/2026-04-28/obsah-1-dokumentace-2-v-pisy}"
PAPERBRIEF_ROOT="${PAPERBRIEF_ROOT:-/Users/jakub.hajny/Documents/Codex/2026-04-26/paperbrief}"
CLOCK_ROOT="${CLOCK_ROOT:-/Users/jakub.hajny/Documents/Codex/2026-04-29/vytvo-animaci-hodin-pro-ely-m}"

SUITE_PORT="${CLINICAL_SUITE_PORT:-8220}"
SUITE_HOST="${CLINICAL_SUITE_HOST:-127.0.0.1}"
SUITE_URL="http://${SUITE_HOST}:${SUITE_PORT}/"
SUITE_PID_FILE="$ROOT/.clinical-suite.pid"
SUITE_LOG_FILE="$ROOT/.clinical-suite.log"

PAPERBRIEF_PORT="${PAPERBRIEF_PORT:-8000}"
PAPERBRIEF_HOST="${PAPERBRIEF_HOST:-127.0.0.1}"
PAPERBRIEF_URL="http://${PAPERBRIEF_HOST}:${PAPERBRIEF_PORT}/health"
PAPERBRIEF_PID_FILE="$ROOT/.paperbrief.pid"
PAPERBRIEF_LOG_FILE="$ROOT/.paperbrief.log"

start_synapse() {
  local port="${SYNAPSE_PORT:-3000}"
  local host="${SYNAPSE_HOST:-127.0.0.1}"
  local url_host="${SYNAPSE_URL_HOST:-127.0.0.1}"
  local url="http://${url_host}:${port}/"
  local pid_file="$SYNAPSE_ROOT/.synapse-dev.pid"
  local log_file="$SYNAPSE_ROOT/.synapse-dev.log"

  if curl -fsS --max-time 2 "$url" >/dev/null 2>&1; then
    echo "Synapse already running: $url"
    return 0
  fi

  if [[ ! -x "$SYNAPSE_ROOT/node_modules/.bin/next" ]]; then
    echo "Synapse dependencies are missing: $SYNAPSE_ROOT/node_modules/.bin/next"
    echo "Run in Synapse first: npm install"
    return 1
  fi

  if [[ -f "$pid_file" ]]; then
    local old_pid
    old_pid="$(cat "$pid_file" 2>/dev/null || true)"
    if [[ -n "$old_pid" ]]; then
      kill "$old_pid" >/dev/null 2>&1 || true
    fi
    rm -f "$pid_file"
  fi

  echo "Starting Synapse on $url"
  echo "Log: $log_file"
  cd "$SYNAPSE_ROOT" || return 1
  nohup "$SYNAPSE_ROOT/node_modules/.bin/next" dev --hostname "$host" --port "$port" >> "$log_file" 2>&1 &
  echo $! > "$pid_file"

  for _ in {1..30}; do
    if curl -fsS --max-time 2 "$url" >/dev/null 2>&1; then
      echo "Synapse is running: $url"
      return 0
    fi
    sleep 1
  done

  echo "Synapse did not become ready. Last log lines:"
  tail -40 "$log_file" 2>/dev/null || true
  return 1
}

start_clock() {
  local port="${THERAPY_CLOCK_PORT:-8123}"
  local host="${THERAPY_CLOCK_HOST:-127.0.0.1}"
  local url_host="${THERAPY_CLOCK_URL_HOST:-127.0.0.1}"
  local url="http://${url_host}:${port}/"
  local pid_file="$CLOCK_ROOT/.therapy-clock.pid"
  local log_file="$CLOCK_ROOT/.therapy-clock.log"

  if curl -fsS --max-time 2 "$url" >/dev/null 2>&1; then
    echo "Therapy Clock already running: $url"
    return 0
  fi

  if [[ -f "$pid_file" ]]; then
    local old_pid
    old_pid="$(cat "$pid_file" 2>/dev/null || true)"
    if [[ -n "$old_pid" ]]; then
      kill "$old_pid" >/dev/null 2>&1 || true
    fi
    rm -f "$pid_file"
  fi

  echo "Starting Therapy Clock on $url"
  echo "Log: $log_file"
  cd "$CLOCK_ROOT" || return 1
  nohup python3 -m http.server "$port" --bind "$host" >> "$log_file" 2>&1 &
  echo $! > "$pid_file"

  for _ in {1..20}; do
    if curl -fsS --max-time 2 "$url" >/dev/null 2>&1; then
      echo "Therapy Clock is running: $url"
      return 0
    fi
    sleep 1
  done

  echo "Therapy Clock did not become ready. Last log lines:"
  tail -40 "$log_file" 2>/dev/null || true
  return 1
}

start_paperbrief() {
  if curl -fsS --max-time 2 "$PAPERBRIEF_URL" >/dev/null 2>&1; then
    echo "PaperBrief already running: http://${PAPERBRIEF_HOST}:${PAPERBRIEF_PORT}/"
    return 0
  fi

  if [[ -f "$PAPERBRIEF_PID_FILE" ]]; then
    OLD_PID="$(cat "$PAPERBRIEF_PID_FILE" 2>/dev/null || true)"
    if [[ -n "$OLD_PID" ]]; then
      kill "$OLD_PID" >/dev/null 2>&1 || true
    fi
    rm -f "$PAPERBRIEF_PID_FILE"
  fi

  if [[ ! -x "$PAPERBRIEF_ROOT/.venv/bin/uvicorn" ]]; then
    echo "PaperBrief virtualenv is missing uvicorn: $PAPERBRIEF_ROOT/.venv/bin/uvicorn"
    echo "Run in PaperBrief first: python3 -m venv .venv && .venv/bin/pip install -r requirements.txt"
    return 1
  fi

  echo "Starting PaperBrief on http://${PAPERBRIEF_HOST}:${PAPERBRIEF_PORT}/"
  echo "Log: $PAPERBRIEF_LOG_FILE"
  cd "$PAPERBRIEF_ROOT" || return 1
  nohup "$PAPERBRIEF_ROOT/.venv/bin/uvicorn" backend.main:app --host "$PAPERBRIEF_HOST" --port "$PAPERBRIEF_PORT" >> "$PAPERBRIEF_LOG_FILE" 2>&1 &
  echo $! > "$PAPERBRIEF_PID_FILE"

  for _ in {1..30}; do
    if curl -fsS --max-time 2 "$PAPERBRIEF_URL" >/dev/null 2>&1; then
      echo "PaperBrief is running: http://${PAPERBRIEF_HOST}:${PAPERBRIEF_PORT}/"
      return 0
    fi
    sleep 1
  done

  echo "PaperBrief did not become ready. Last log lines:"
  tail -40 "$PAPERBRIEF_LOG_FILE" 2>/dev/null || true
  return 1
}

start_dashboard() {
  if curl -fsS --max-time 2 "$SUITE_URL" >/dev/null 2>&1; then
    echo "Clinical Suite already running: $SUITE_URL"
    return 0
  fi

  if [[ -f "$SUITE_PID_FILE" ]]; then
    OLD_PID="$(cat "$SUITE_PID_FILE" 2>/dev/null || true)"
    if [[ -n "$OLD_PID" ]]; then
      kill "$OLD_PID" >/dev/null 2>&1 || true
    fi
    rm -f "$SUITE_PID_FILE"
  fi

  echo "Starting Clinical Suite on $SUITE_URL"
  echo "Log: $SUITE_LOG_FILE"
  cd "$ROOT" || return 1
  nohup python3 -m http.server "$SUITE_PORT" --bind "$SUITE_HOST" >> "$SUITE_LOG_FILE" 2>&1 &
  echo $! > "$SUITE_PID_FILE"

  for _ in {1..20}; do
    if curl -fsS --max-time 2 "$SUITE_URL" >/dev/null 2>&1; then
      echo "Clinical Suite is running: $SUITE_URL"
      return 0
    fi
    sleep 1
  done

  echo "Clinical Suite did not become ready. Last log lines:"
  tail -40 "$SUITE_LOG_FILE" 2>/dev/null || true
  return 1
}

FAILED=0

start_synapse || FAILED=1
start_paperbrief || FAILED=1
start_clock || FAILED=1
start_dashboard || FAILED=1
echo "$SUITE_URL"

exit "$FAILED"
