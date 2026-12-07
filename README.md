# HISP EHR FHIR Implementation Guide

This repository builds the **HISP EHR FHIR R4 Implementation Guide** (IG).
HISP EHR is the open-source electronic health record of HISP Rwanda. Its
backend serves a FHIR R4 API and exchanges data with other FHIR servers. This
IG is the public contract for that API: what the EHR sends, what it accepts,
which codes and identifiers it uses, and how other systems talk to it.

- Status: **draft**, version 0.1.0.
- Canonical base: `https://fhir.hisprwanda.org/ehr` (provisional, see
  [docs/naming-proposal.md](docs/naming-proposal.md)).
- Package id: `org.hisprwanda.fhir.ehr`.
- Deployments may carry a local brand name. They all follow this IG.

## Build it locally

You need:

| Tool | Version | Why |
|---|---|---|
| Java | 17 or newer (CI uses 21) | IG Publisher, validator |
| Node.js | 24 | SUSHI |
| Ruby + Jekyll | Ruby 3.x, `gem install jekyll` | IG Publisher renders the pages with Jekyll |
| rsync, curl | any | build scripts |

All pinned versions are in [scripts/versions.env](scripts/versions.env).

```bash
make install              # npm ci: installs the pinned SUSHI
make sushi                # FSH → FHIR JSON in fsh-generated/ (fast check)
make validate-examples    # SUSHI, then the HL7 validator on every example
IG_TRUST_TEMPLATE=1 make build   # SUSHI + IG Publisher; the site is in output/
make qa                   # fails when output/qa.json has errors
make clean
```

Notes:

- The first build downloads the IG Publisher and the FHIR packages. It takes
  several minutes.
- The HL7 base template runs build scripts, so the IG Publisher asks you to
  trust it. `IG_TRUST_TEMPLATE=1` passes `-trust-template fhir.base.template`;
  the Publisher remembers it in `~/.fhir/fhir-settings.json`.
- The IG Publisher refuses a folder path with a space in it. The build script
  then builds in a copy (`IG_BUILD_DIR`, default in the temp folder) and
  copies `output/` back.
- `make build-offline` builds without the terminology server (faster, less
  checking).

Open `output/index.html` for the IG and `output/qa.html` for the QA report.

## Layout

```
sushi-config.yaml    IG settings, pages and menu
ig.ini               IG Publisher entry (template)
input/fsh/           profiles, extensions, terminology, examples, API (FSH)
input/pagecontent/   the narrative pages (Markdown)
input/images/        diagrams
scripts/             build, download and check scripts
docs/                working notes: inventory, naming, plan, open questions,
                     backend follow-ups (not published)
```

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).
