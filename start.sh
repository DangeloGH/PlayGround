#!/usr/bin/env bash
set -euo pipefail
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PORT="${PORT:-3000}"
[[ "$PORT" =~ ^[0-9]+$ ]] || { echo 'PORT must be numeric.' >&2; exit 1; }
(( PORT > 0 && PORT < 65536 )) || { echo 'PORT must be between 1 and 65535.' >&2; exit 1; }
DIST_DIR="$PROJECT_DIR/dist"
mkdir -p "$DIST_DIR"
if [[ -z "$(find "$DIST_DIR" -name 'index.html' -type f -print -quit 2>/dev/null)" ]]; then
  echo "Missing dist/index.html" >&2
  exit 1
fi
if [[ -n "${OPENCODE_WEB_DIR:-}" ]]; then
  mkdir -p "$OPENCODE_WEB_DIR"
  node -e 'const fs=require("node:fs"); const p=process.argv[1], d=process.argv[2]; fs.writeFileSync(p, JSON.stringify({project:d,directory:require("node:path").resolve(d,"dist")}))' "$OPENCODE_WEB_DIR/deployment-output.json" "$PROJECT_DIR"
fi
export PORT
cd "$PROJECT_DIR"
echo "Serving $DIST_DIR on 0.0.0.0:$PORT"
exec python3 -m http.server "$PORT" --bind 0.0.0.0 --directory "$DIST_DIR"
