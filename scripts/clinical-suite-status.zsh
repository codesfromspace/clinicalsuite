#!/bin/zsh
set -u

check_url() {
  local label="$1"
  local url="$2"
  if curl -fsS --max-time 2 "$url" >/dev/null 2>&1; then
    echo "$label is running: $url"
  else
    echo "$label is not responding: $url"
  fi
}

check_url "Clinical Suite" "${CLINICAL_SUITE_URL:-http://127.0.0.1:8220/}"
check_url "Synapse" "${SYNAPSE_URL:-http://127.0.0.1:3000/}"
check_url "PaperBrief" "${PAPERBRIEF_URL:-http://127.0.0.1:8000/health}"
check_url "Therapy Clock" "${THERAPY_CLOCK_URL:-http://127.0.0.1:8123/}"
