# Plan

How this repository will be built, phase by phase. Names in this file use the
provisional names from [naming-proposal.md](naming-proposal.md); they change
if you choose other names.

## Repository layout (from Phase 1)

```
emr-fhir-ig/
├── sushi-config.yaml          # IG settings, pages menu, dependencies (not FSHOnly)
├── ig.ini                     # IG Publisher entry: template and IG file
├── input/
│   ├── fsh/
│   │   ├── aliases.fsh
│   │   ├── profiles/          # one file per profile
│   │   ├── extensions/
│   │   ├── codesystems/
│   │   ├── valuesets/
│   │   ├── namingsystems/
│   │   ├── capability/        # CapabilityStatement, SearchParameters (Phase 4)
│   │   └── examples/          # FSH Instances (Phase 3)
│   ├── examples/              # JSON examples, when FSH is not practical
│   ├── pagecontent/           # Markdown pages
│   ├── images/                # diagrams (rendered or source)
│   └── includes/              # page fragments, if needed
├── scripts/
│   ├── _updatePublisher.sh    # downloads the pinned IG Publisher, checks its sha256
│   ├── _genonce.sh            # runs SUSHI + IG Publisher once
│   └── versions.env           # the ONE place tool versions are pinned
├── Makefile                   # build, sushi, validate-examples, clean
├── package.json               # pins fsh-sushi for npx / CI
├── .github/workflows/build.yml
├── docs/                      # working notes (this folder), not published
├── README.md
├── CONTRIBUTING.md
└── RELEASING.md               # Phase 7
```

Not committed (`.gitignore`): `output/`, `temp/`, `template/`,
`fsh-generated/`, `input-cache/`.

## Tool versions to pin

Looked up on 2026-12-07 (npm registry, GitHub releases, nodejs.org,
Adoptium). Phase 1 writes them in `scripts/versions.env` and checks the
downloads with a sha256.

| Tool | Version | Source | Note |
|---|---|---|---|
| SUSHI (`fsh-sushi`) | 3.21.1 | npm | Same as the backend (`package.json:208`). |
| HL7 IG Publisher (`publisher.jar`) | 3.0.9 | github.com/HL7/fhir-ig-publisher, released 2026-12-03 | |
| HL7 validator (`validator_cli.jar`) | 7.0.9 | github.com/hapifhir/org.hl7.fhir.core, released 2026-12-03 | The backend pins 7.0.6 (`scripts/fhir/downloadValidator.sh:7`). Use the same version in both, see decision D5. |
| Node.js | 24 LTS (24.23.0) | nodejs.org | Same major as the backend CI. 26 LTS (26.14.0) is newer; see D5. |
| Java | 21 (Temurin) | Adoptium | Same as the backend CI. 25 is the newest LTS; the publisher needs 17 or newer. |
| Ruby / Jekyll | the versions the IG Publisher documentation asks for | | Checked in Phase 1 with a real build. |
| IG template | `fhir.base.template` | HL7 | Phase 1 pins the version that builds; `#current` is not used, so builds stay repeatable. |

## Pages (Phase 5 menu)

1. **Home** (`index.md`): what HISP EHR is, who the IG is for, status (draft),
   how to read it, local brand names.
2. **Overview** (`overview.md`): architecture diagram: gateway, fhir service,
   read-only database access, push, referrals.
3. **Identifiers** (`identifiers.md`): canonical base, fixed and configurable
   systems, deployment id rule, system + value matching, FHIR id rules.
4. **Terminology** (`terminology.md`): local + standard codings, mapping
   workflow, vital signs, lab interpretation, units.
5. **Resources**: one page per profile (16), generated profile pages plus an
   intro (`StructureDefinition-*-intro.md`).
6. **Workflows**:
   - `reading.md`: read, search, paging, `$everything`.
   - `push.md`: push exchange.
   - `lab-referral.md`: lab referral with sequence diagram. The
     CapabilityStatement links here (see follow-up F2).
   - `client-registry.md`: behind a switch, not live.
7. **Security** (`security.md`): SMART Backend Services, scopes, staff access,
   facility scope, audit (Phase 4).
8. **API** (`api.md`): CapabilityStatement, errors, status codes, `Prefer`
   (Phase 4).
9. **Country adaptation** (`country-adaptation.md`), with a "country pack"
   checklist.
10. **Conformance expectations** (`conformance.md`) for senders and receivers.
11. **Change log** (`changes.md`), **Glossary** (`glossary.md`),
    **Downloads** (`downloads.md`).

Menu: Home · Overview · Profiles · Terminology · Identifiers · Workflows ·
Security & API · Country adaptation · Artifacts · Downloads · Change log.

## Diagrams

The IG Publisher renders PlantUML. Mermaid support depends on the template
version. Proposal: PlantUML for sequence diagrams (referral, token, push) and
simple box diagrams. Checked in Phase 1.

## Continuous integration (Phase 1)

GitHub Actions on every pull request:

1. Set up Java 21, Node 24, Ruby + Jekyll.
2. `npm ci` (pinned SUSHI), SUSHI build: fail on any error.
3. Download the pinned IG Publisher (cached, sha256 checked), run it.
4. Read `output/qa.json`: fail when `errs > 0`.
5. Upload `output/qa.html` (and the full `output/` as a separate artifact).

Phase 7 adds publishing (GitHub Pages) on `main`.

## Phases (as briefed)

| Phase | Branch | Result |
|---|---|---|
| 0 | `feature/ig-inventory` | these docs |
| 1 | `feature/ig-scaffold` | layout, scripts, CI, placeholder home page |
| 2 | `feature/ig-conformance` | profiles, CodeSystems, ValueSets, NamingSystems, extension |
| 3 | `feature/ig-examples` | examples from the golden fixtures |
| 4 | `feature/ig-api` | CapabilityStatement, search, `$everything`, security |
| 5 | `feature/ig-pages` | narrative pages |
| 6 | `feature/ig-quality` | QA, links, brand check, spelling |
| 7 | `feature/ig-publishing` | publishing, versioning, RELEASING.md |
| 8 | `feature/ig-backend-integration` | backend integration plan (document only) |

Git: trunk-based like the backend: `main` is the only long-lived branch;
each phase branches from `main`. Conventional Commits
(`feat(ig): ...`, `docs(ig): ...`, `ci: ...`). Merging is yours.

## Decisions for you

- **D1. Names.** Decided for development (provisional):
  `https://fhir.hisprwanda.org/ehr`, `org.hisprwanda.fhir.ehr`. Final names
  before go-live ([naming-proposal.md](naming-proposal.md)).
- **D2. Profile ids with a prefix** (`hisp-ehr-patient`) or without (`patient`).
- **D3. Two Task profiles or one.** The Task facility A sends and the Task
  facility B serves have different shapes (inventory section 2, Task). Two
  profiles (`hisp-ehr-referral-task-request` and `hisp-ehr-referral-task`)
  would be more exact, but the backend claims one profile URL for both. One
  profile with clear rules is simpler. My recommendation: one profile now.
- **D4. Profiles for AuditEvent and Bundles.** The backend sends no profile
  for AuditEvent and Bundles. Should the IG add profiles for them (the backend
  would then claim them), or only describe them on pages and in examples? My
  recommendation: pages and examples only, for now.
- **D5. Tool alignment.** Use the newest validator (7.0.9) and ask the backend
  to move from 7.0.6, or pin 7.0.6 here too. Node 24 (as the backend) or 26.
  My recommendation: validator 7.0.9 in both (follow-up F9), Node 24.
- **D6. Dependencies.** The SMART App Launch IG as a dependency (only to
  reference its pages), and `hl7.terminology.r4` (needed to validate the HL7
  code systems). My recommendation: `hl7.terminology.r4` yes; SMART App Launch
  as a link only, not a dependency, because we don't claim its profiles.
- **D7. IG version.** Start at `0.1.0` (as the backend's FSH) with status
  `draft`, and say which backend commit it describes.
- **D8. Relation to emr-docs.** `fhir-ig/README.md` says the human guide lives
  in emr-docs ("FHIR API" section). Should those pages move here, link here,
  or stay as user documentation?
- **D9. Publisher name.** "HISP Rwanda" (as the backend) or "HISP".

Open questions about facts in the code are in
[open-questions.md](open-questions.md). Changes the backend needs are in
[backend-follow-ups.md](backend-follow-ups.md).
