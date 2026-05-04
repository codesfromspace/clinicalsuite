#!/bin/zsh
set -u

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
URL="${CLINICAL_SUITE_URL:-http://127.0.0.1:8220/}"

zsh "$ROOT/scripts/clinical-suite-start.zsh"

if [[ -x "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" ]]; then
  "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --app="$URL" >/dev/null 2>&1 &
else
  open "$URL"
fi
