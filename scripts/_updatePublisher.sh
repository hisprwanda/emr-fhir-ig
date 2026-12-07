#!/usr/bin/env bash
# Downloads the pinned HL7 IG Publisher to input-cache/publisher.jar and checks
# its sha256. Does nothing when the right file is already there.
set -euo pipefail
cd "$(dirname "$0")/.."
# shellcheck source=versions.env
source scripts/versions.env

JAR=input-cache/publisher.jar
URL="https://github.com/HL7/fhir-ig-publisher/releases/download/${PUBLISHER_VERSION}/publisher.jar"
check() { echo "${PUBLISHER_SHA256}  ${JAR}" | sha256sum -c --status; }

mkdir -p input-cache
if [[ -f "$JAR" ]] && check; then
  echo "IG Publisher ${PUBLISHER_VERSION} already present"
  exit 0
fi
echo "Downloading IG Publisher ${PUBLISHER_VERSION}..."
curl -fsSL -o "${JAR}.part" "$URL"
mv "${JAR}.part" "$JAR"
if ! check; then
  echo "Checksum mismatch for ${JAR}; refusing to use it" >&2
  rm -f "$JAR"
  exit 1
fi
echo "IG Publisher ${PUBLISHER_VERSION} ready at ${JAR}"
