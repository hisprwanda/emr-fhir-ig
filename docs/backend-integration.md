# Backend integration

How the EHR backend (`emr-backend`) moves to this IG. Nothing here has been
done in the backend yet: this repository never changes it. Each step is a
backend pull request, made by the backend team.

## 1. What changes

Today the backend holds a **machine-readable IG** in `fhir-ig/` (FSH
profiles only, `FSHOnly`) under the old names. This repository replaces it
with the full IG, under the new names:

| | Today (backend) | After |
|---|---|---|
| Canonical base | the old base (`libs/fhir/src/constants/canonical.ts`) | `https://fhir.hisprwanda.org/ehr` |
| Profiles | `fhir-ig/input/fsh/profiles/*.fsh`, URLs `.../StructureDefinition/<OldName>` | this repo, ids `hisp-ehr-*` |
| Condition extension | `.../StructureDefinition/case-status` | `.../StructureDefinition/condition-case-status` |
| Validation | `scripts/fhir/validate.sh` against `fhir-ig/fsh-generated` | against the pinned release of `org.hisprwanda.fhir.ehr` |
| Human guide | the "FHIR API" section in the docs site | `https://fhir.hisprwanda.org/ehr/` (the docs site links to it) |

The full old → new table and the list of every backend file to change, with
line numbers, is in [`naming-proposal.md`](naming-proposal.md#backend-files-that-must-change).

## 2. The rename (follow-up F1), file by file

One backend PR, `feat(fhir): use the HISP EHR IG names`. In order:

1. **Constants** (this changes every output):
   - `libs/fhir/src/constants/canonical.ts`: `FHIR_CANONICAL_BASE =
     'https://fhir.hisprwanda.org/ehr'`.
   - `libs/fhir/src/constants/profiles.ts`: map each resource type to the
     profile id of this IG (`hisp-ehr-patient`, ..., see
     [`naming-proposal.md`](naming-proposal.md#profiles)); `profileUrl()`
     builds `{base}/StructureDefinition/{id}`.
   - `libs/fhir/src/mappers/condition.ts`: extension URL
     `{base}/StructureDefinition/condition-case-status`.
2. **Other output text**: `mappers/capabilityStatement.ts` (software name
   "HISP EHR"), `apps/fhir/src/services/capability.ts` (link to
   `lab-referral.html`, F2), `mappers/auditEvent.ts` (display texts),
   `services/outbox/bundleAssembler.ts` (the outbox name).
3. **Stored URLs**: a new clinical-care migration that rewrites the concept
   source systems stored under the old base (see the migration and seed named
   in `naming-proposal.md`). Do not edit the old migration.
4. **Fixtures and tests**: regenerate every
   `libs/fhir/src/tests/fixtures/**/*.expected.json` with the golden test
   update command, and check the diff only changes names. Update the test base
   URL in `libs/fhir/src/tests/golden.ts` and the spec files listed.
5. **Config and comments**: `.env.example`, Swagger examples, comments (F10).
6. **Remove** `fhir-ig/input`, `fhir-ig/sushi-config.yaml` and the `fhir:sushi`
   script (step 3 below replaces them).

Identifiers already sent under the old names (if any system received them)
are a data migration for the receiver; while FHIR is not live anywhere, there
are none.

## 3. Validate against the pinned IG package (F8, F9)

The backend validates its output against a **released** version of this IG,
not against its own copy of the profiles.

- Pin the version in one place, for example `scripts/fhir/versions.env`:

  ```
  IG_PACKAGE=org.hisprwanda.fhir.ehr
  IG_VERSION=0.1.0
  VALIDATOR_VERSION=7.0.9
  ```

- In `scripts/fhir/validate.sh`, replace the SUSHI step and
  `-ig fhir-ig/fsh-generated/resources` with the package:

  ```bash
  # The package from the IG GitHub release, cached in .cache/fhir/
  curl -fsSL -o ".cache/fhir/ig-${IG_VERSION}.tgz" \
    "https://github.com/<owner>/emr-fhir-ig/releases/download/v${IG_VERSION}/package.tgz"
  ARGS=(-jar .cache/fhir/validator_cli.jar -version 4.0.1
    -ig ".cache/fhir/ig-${IG_VERSION}.tgz"
    -ig hl7.terminology.r4#7.5.0
    ...)
  ```

  (Once the package is on packages.fhir.org, `-ig org.hisprwanda.fhir.ehr#0.1.0`
  is enough.)
- Stop validating `fhir-ig/fsh-generated/resources` (the definitions are
  validated in this repository).
- Use the same validator version as this IG (`scripts/versions.env`).

The known warnings are the same as in [`known-warnings.md`](known-warnings.md).

## 4. What stays in the backend's `fhir-ig/`

| Keep | Why |
|---|---|
| `bruno/` | API requests for developers; they test the running server, not the IG |
| `ci/fhir-conformance.yml` | runs the integration tests and the validator |
| `README.md` | rewrite: link to the published IG and to this repository, explain the pinned version |

Everything else goes (step 2.6). The folder could be renamed `fhir/` later.

## 5. The flow for a change

A backend change that changes the FHIR output:

1. **IG PR** in this repository: the profile, examples and pages; the PR says
   which backend branch produces it. CI must be green.
2. **IG release**: `vX.Y.Z` (see [`RELEASING.md`](../RELEASING.md)).
3. **Backend PR**: the mapper change, the regenerated golden files, and the
   bump of `IG_VERSION`. `yarn fhir:validate` must pass against the new
   package.
4. The IG's `changes.md` names the backend version that ships it.

A change that only touches the IG (text, examples) needs no backend change.

To check a backend branch against an unreleased IG, build this repo
(`make sushi`) and point the validator at `fsh-generated/resources` with
`-ig ../emr-fhir-ig/fsh-generated/resources`.

## 6. All follow-ups

The list, with details, is in [`backend-follow-ups.md`](backend-follow-ups.md):

| | Follow-up | When |
|---|---|---|
| F1 | Rename to the new names | before FHIR is live anywhere |
| F2 | CapabilityStatement documentation link → `lab-referral.html` | with F1 |
| F3 | Configurable national facility id system | planned |
| F4 | Extra `meta.profile` claims for national profiles | planned |
| F5 | Write scopes in the SMART discovery document | soon |
| F6 | `_lastUpdated` for every type in the CapabilityStatement | soon |
| F7 | Client registry settings in `.env.example` | soon |
| F8 | Validate against a pinned IG release | after the first IG release |
| F9 | Same validator version as the IG | with F8 |
| F10 | Neutral wording in comments | with F1 |
| F11 | Served CapabilityStatement aligned with the IG (`instantiates`, texts) | with F1 |

Open questions that need a backend or product answer are in
[`open-questions.md`](open-questions.md).
