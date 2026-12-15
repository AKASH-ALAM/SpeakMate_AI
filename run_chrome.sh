#!/usr/bin/env bash
set -euo pipefail

# Launch SpeakMate in Google Chrome on a fixed port so localStorage preferences
# (onboarding and study settings) persist across runs.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

if ! command -v flutter >/dev/null 2>&1; then
  echo "Error: 'flutter' was not found in PATH." >&2
  exit 1
fi

has_web_port=false
for arg in "$@"; do
  case "$arg" in
    --web-port|--web-port=*)
      has_web_port=true
      break
      ;;
  esac
done

WEB_PORT="${WEB_PORT:-8080}"

if [ "$has_web_port" = true ]; then
  exec flutter run -d chrome "$@"
else
  exec flutter run -d chrome --web-port="$WEB_PORT" "$@"
fi
