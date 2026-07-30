#!/bin/bash
# Launch Playwright-bundled Chromium with CDP for local debugging.
# Usage: bash start_chrome_cdp.sh [port]
set -euo pipefail

PORT="${1:-9222}"
PROFILE_DIR="${TMPDIR:-/tmp}/chrome-debug-profile-$$"

CHROME="$(python3 -c "import os; from playwright._impl._driver import compute_driver_executable; print(os.path.join(os.path.dirname(compute_driver_executable()), 'package', '.local-browsers'))" 2>/dev/null || true)"
# Fallback: look in the default playwright cache
if [ -z "${CHROME}" ] || [ ! -d "${CHROME}" ]; then
  CHROME="$(ls -d ~/.cache/ms-playwright/chromium-*/chrome-linux*/chrome 2>/dev/null | head -n1)"
fi
if [ -z "${CHROME}" ] || [ ! -x "${CHROME}" ]; then
  echo "Chromium not found. Run: playwright install chromium" >&2
  exit 1
fi

HEADLESS_FLAGS=(--headless=new --disable-gpu)
# Override: set NO_HEADLESS=1 to run in headed mode (needs a real DISPLAY).
if [ "${NO_HEADLESS:-0}" = "1" ] && [ -n "${DISPLAY:-}" ]; then
  HEADLESS_FLAGS=()
fi

echo "starting: ${CHROME} on :${PORT}"
echo "profile : ${PROFILE_DIR}"
exec "${CHROME}" \
  --remote-debugging-port="${PORT}" \
  --user-data-dir="${PROFILE_DIR}" \
  --remote-allow-origins=* \
  --no-first-run --no-default-browser-check \
  --no-sandbox --hide-scrollbars \
  "${HEADLESS_FLAGS[@]}" \
  "${@:2}" \
  about:blank
