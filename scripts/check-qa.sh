#!/usr/bin/env bash
# Fails when the IG Publisher QA report has errors. Prints the counts.
set -euo pipefail
cd "$(dirname "$0")/.."
QA=output/qa.json
[[ -f "$QA" ]] || { echo "No $QA: build the IG first" >&2; exit 1; }
node -e '
  const qa = require(process.argv[1]);
  console.log(`QA: ${qa.errs} errors, ${qa.warnings} warnings, ${qa.hints} hints`);
  process.exit(qa.errs > 0 ? 1 : 0);
' "$PWD/$QA"
