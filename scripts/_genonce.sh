#!/usr/bin/env bash
# Builds the IG once: SUSHI, then the IG Publisher. The result is in output/;
# the QA report is output/qa.html. Extra arguments go to the IG Publisher,
# for example `-tx n/a` to build without the terminology server.
#
# The IG Publisher refuses a folder path with a space in it, and a folder with
# its own copy of SUSHI in node_modules/. In either case the sources are copied
# to IG_BUILD_DIR (default: a folder in the temp dir), the IG is built there,
# and output/ is copied back. The Publisher runs the pinned SUSHI from
# node_modules/.bin, put on the PATH.
#
# The HL7 base template runs build scripts, so the IG Publisher asks you to
# trust it once. Set IG_TRUST_TEMPLATE=1 to pass `-trust-template
# fhir.base.template` (the Publisher then records the trust in
# ~/.fhir/fhir-settings.json). CI sets it.
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT="$PWD"
ARGS=(-ig .)
if [[ "${IG_TRUST_TEMPLATE:-}" == 1 ]]; then
  ARGS+=(-trust-template fhir.base.template)
fi

scripts/_updatePublisher.sh
npx --no-install sushi build .
export PATH="$ROOT/node_modules/.bin:$PATH"

if [[ "$ROOT" == *" "* || -d node_modules ]]; then
  BUILD="${IG_BUILD_DIR:-${TMPDIR:-/tmp}/hisp-ehr-ig-build}"
  [[ "$BUILD" != *" "* ]] || { echo "IG_BUILD_DIR must not contain a space" >&2; exit 1; }
  echo "Building in $BUILD (the path has a space, or node_modules/ is present)"
  mkdir -p "$BUILD"
  rsync -a --delete --exclude output/ --exclude temp/ --exclude template/ \
    --exclude node_modules/ --exclude .git/ "$ROOT/" "$BUILD/"
  (cd "$BUILD" && java -Xmx4g -jar input-cache/publisher.jar "${ARGS[@]}" "$@")
  rsync -a --delete "$BUILD/output/" "$ROOT/output/"
else
  java -Xmx4g -jar input-cache/publisher.jar "${ARGS[@]}" "$@"
fi
