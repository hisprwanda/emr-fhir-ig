#!/usr/bin/env bash
# Downloads the pinned HL7 validator to input-cache/validator_cli.jar and
# checks its sha256.
set -euo pipefail
cd "$(dirname "$0")/.."
# shellcheck source=versions.env
source scripts/versions.env

JAR=input-cache/validator_cli.jar
URL="https://github.com/hapifhir/org.hl7.fhir.core/releases/download/${VALIDATOR_VERSION}/validator_cli.jar"
check() { echo "${VALIDATOR_SHA256}  ${JAR}" | sha256sum -c --status; }

mkdir -p input-cache
if [[ -f "$JAR" ]] && check; then
  echo "HL7 validator ${VALIDATOR_VERSION} already present"
  exit 0
fi
echo "Downloading HL7 validator ${VALIDATOR_VERSION}..."
curl -fsSL -o "${JAR}.part" "$URL"
mv "${JAR}.part" "$JAR"
if ! check; then
  echo "Checksum mismatch for ${JAR}; refusing to use it" >&2
  rm -f "$JAR"
  exit 1
fi
echo "HL7 validator ${VALIDATOR_VERSION} ready at ${JAR}"
