#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL to capture.}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR to the evidence output directory.}"
: "${RUNTIME_DIR:?RUNTIME_DIR must point to the installed OMGithub runtime.}"
[[ "$CAPTURE_URL" == http://* || "$CAPTURE_URL" == https://* ]] || { echo 'CAPTURE_URL must be an HTTP(S) URL.' >&2; exit 1; }
[[ "$CAPTURE_DIR" = /* ]] || { echo 'CAPTURE_DIR must be an absolute path.' >&2; exit 1; }

/usr/bin/time -p mkdir -p "$CAPTURE_DIR"
cd "$PROJECT_DIR"
# The runtime capture opens this exact URL in its managed headed browser, waits
# for rendered content, clicks a single Play button when available, writes the
# requested desktop/mobile PNGs, and closes the browser before returning.
CAPTURE_STRICT=1 CAPTURE_READY_SELECTOR='body' /usr/bin/time -p node "$RUNTIME_DIR/scripts/default-capture.mjs"
/usr/bin/time -p test -s "$CAPTURE_DIR/final-desktop.png"
/usr/bin/time -p test -s "$CAPTURE_DIR/final-mobile.png"
