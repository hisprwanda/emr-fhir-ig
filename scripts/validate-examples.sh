#!/usr/bin/env bash
# Validates every example (fsh-generated/resources and input/examples) against
# this IG's profiles with the pinned HL7 validator. Exits non-zero on any
# error. Run `make sushi` first.
set -euo pipefail
cd "$(dirname "$0")/.."
# shellcheck source=versions.env
source scripts/versions.env

scripts/_updateValidator.sh
mapfile -t FILES < <(
  { grep -l '"resourceType"' fsh-generated/resources/*.json 2>/dev/null \
      | grep -vE '/(StructureDefinition|CodeSystem|ValueSet|NamingSystem|ImplementationGuide|CapabilityStatement|SearchParameter|OperationDefinition)-' || true
    find input/examples -name '*.json' 2>/dev/null || true; } | sort -u
)
if [[ ${#FILES[@]} -eq 0 ]]; then
  echo "No examples to validate"
  exit 0
fi
echo "Validating ${#FILES[@]} examples"
java -jar input-cache/validator_cli.jar -version "${FHIR_VERSION}" \
  -ig fsh-generated/resources -ig hl7.terminology.r4#7.5.0 \
  -output input-cache/validation.json "${FILES[@]}" | tail -n 40
node -e '
  const doc = require(process.argv[1]);
  const oos = doc.resourceType === "Bundle" ? (doc.entry || []).map((e) => e.resource) : [doc];
  let errors = 0;
  for (const oo of oos) for (const i of oo.issue || [])
    if (i.severity === "error" || i.severity === "fatal") errors++;
  console.log(`examples: ${errors} errors`);
  process.exit(errors ? 1 : 0);
' "$PWD/input-cache/validation.json"
