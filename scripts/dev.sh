#!/usr/bin/env bash
# Dev mode: builds the IG once, then keeps the IG Publisher running in watch
# mode and serves the site. When you save a file, the changed pages are built
# again; refresh the browser to see them.
#
#   make dev                 # http://localhost:8090
#   DEV_PORT=9000 make dev   # another port
#
# The Publisher runs in its fast watch mode (-rapido -watch): it rebuilds
# only what changed, and runs SUSHI itself when an FSH file changes.
# - When the folder path has a space, or node_modules/ is present, the sources
#   are copied to IG_BUILD_DIR (as in _genonce.sh) and every change is copied
#   there too.
# Stop with Ctrl+C. Dev mode checks less than `make build`: run that before a
# pull request.
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT="$PWD"
PORT="${DEV_PORT:-8090}"
export PATH="$ROOT/node_modules/.bin:$PATH"
if [[ "$ROOT" == *" "* || -d node_modules ]]; then
  BUILD="${IG_BUILD_DIR:-${TMPDIR:-/tmp}/hisp-ehr-ig-build}"
  [[ "$BUILD" != *" "* ]] || { echo "IG_BUILD_DIR must not contain a space" >&2; exit 1; }
else
  BUILD="$ROOT"
fi

copy() {
  [[ "$BUILD" == "$ROOT" ]] && return 0
  rsync -a --delete --exclude output/ --exclude temp/ --exclude template/ \
    --exclude node_modules/ --exclude .git/ --exclude input-cache/ \
    --exclude fsh-generated/ \
    "$ROOT/" "$BUILD/"
}

scripts/_updatePublisher.sh
mkdir -p "$BUILD/input-cache/txcache"
cp -u input-cache/*.jar "$BUILD/input-cache/" 2> /dev/null || true
copy

PIDS=()
cleanup() { kill "${PIDS[@]}" 2>/dev/null || true; }
trap cleanup EXIT INT TERM

echo "Building in $BUILD; the first build takes a few minutes."
(cd "$BUILD" && exec java -Xmx4g -jar input-cache/publisher.jar -ig . -rapido -watch "$@") &
PIDS+=($!)

# Serve the site once the first build has made it.
(
  until [[ -f "$BUILD/output/index.html" ]]; do sleep 2; done
  echo
  echo "==> Site: http://localhost:$PORT  (QA: http://localhost:$PORT/qa.html)"
  echo
  exec python3 -m http.server "$PORT" --bind 127.0.0.1 --directory "$BUILD/output" > /dev/null 2>&1
) &
PIDS+=($!)

# Watch the sources and copy every change to the build folder.
STAMP="$(mktemp)"
NEXT="$(mktemp)"
while kill -0 "${PIDS[0]}" 2> /dev/null; do
  sleep 1
  touch "$NEXT"
  CHANGED="$(find input sushi-config.yaml ig.ini -type f -newer "$STAMP" 2> /dev/null || true)"
  mv "$NEXT" "$STAMP"
  [[ -z "$CHANGED" ]] && continue
  echo "Changed: $(echo "$CHANGED" | tr '\n' ' ')"
  copy
done
echo "The IG Publisher stopped (see above)."
