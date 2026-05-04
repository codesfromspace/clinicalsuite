#!/bin/zsh
set -u

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
URL="${CLINICAL_SUITE_URL:-http://127.0.0.1:8220/}"

cleanup() {
  zsh "$ROOT/scripts/clinical-suite-stop.zsh" >/dev/null 2>&1 || true
}

trap cleanup INT TERM

zsh "$ROOT/scripts/clinical-suite-start.zsh" || exit 1

if [[ -x "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" ]]; then
  "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --app="$URL" >/dev/null 2>&1 &
else
  open "$URL"
fi

while true; do
  if ! curl -fsS --max-time 2 "$URL" >/dev/null 2>&1; then
    exit 0
  fi
  sleep 15
done
