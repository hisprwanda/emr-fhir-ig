# Naming (Phase 0)

**Status: confirmed for development, provisional (2026-12-07).** The IG and
the backend use these names while both are in development. They will be
reviewed and may change **before FHIR goes live anywhere**. After real data is
sent to another system they can never change (see "Before go-live" below).

## Why this matters

A canonical URL, a profile URL or an identifier system is a permanent name.
Once a receiver stores data with it, we can never change it. FHIR is not live
yet, so this is the last cheap moment to choose.

The current names use a client's brand name (old canonical base
`https://fhir.eseni.hisp.tech`). The product is HISP EHR and runs in several
countries under several brand names, so the names must be neutral.

## Rules the names follow

- The canonical base names the product, not a server, a country or an
  environment. No version, no trailing slash.
- It uses a domain HISP owns, so the IG can be published at that address
  later.
- It is the same for every deployment. It is never configurable.
- A name that is part of a URL uses lower case and hyphens.
- A computable `name` (used by tools and code generators) uses PascalCase.

## Names

| What | Confirmed (provisional) | Other options considered |
|---|---|---|
| Canonical base | **`https://fhir.hisprwanda.org/ehr`** | `https://fhir.hisp.tech/ehr`; `https://fhir.hisprwanda.org` (no product path) |
| Package id | **`org.hisprwanda.fhir.ehr`** (the canonical, reversed) | `tech.hisp.fhir.ehr` |
| IG id (`sushi-config.yaml` `id`) | same as the package id | |
| IG name | `HispEhrImplementationGuide` | |
| IG title | `HISP EHR FHIR Implementation Guide` | |
| Publisher | `HISP Rwanda` (as today) | `HISP` |
| Profile name prefix | **`HispEhr`**, for example `HispEhrPatient` | no prefix (`Patient` is not a good computable name next to base FHIR) |
| Profile id (in the URL) | **`hisp-ehr-patient`** | `patient` |
| CodeSystem ids | keep `local-concept`, `who-eml`, `vaccine`; add `condition-case-status`, `condition-chronicity` | |
| NamingSystem ids | keep `national-id`, `facility-code`, `national-facility-id`, `practitioner-licence`, `deployment-identifiers` | |
| ValueSet ids | `condition-codes`, plus new ones in Phase 2 in the same style (for example `referral-task-status`) | |
| Extension id | `condition-case-status` (today `case-status`) | keep `case-status` |
| Identifier system paths | keep the `/sid/...` paths under the new base | |

### Why `https://fhir.hisprwanda.org/ehr`

- HISP Rwanda owns `hisprwanda.org` and already runs the EHR
  (`emr.hisprwanda.org`) and its documentation (`docs.emr.hisprwanda.org`)
  there.
- The IG will be published at the same address as its canonical base, so a
  profile URL opens the profile's page.
- "HISP Rwanda" is the publisher name, not a country scope. The home page and
  the identifiers page must say clearly that the IG is the same in every
  country.
- `fhir.hisprwanda.org` is a namespace for HISP Rwanda's FHIR work. It does
  not name a server: the EHR's API runs at each deployment's own address.
- `/ehr` names the product. Another product could later use
  `https://fhir.hisprwanda.org/<other>` without a clash.
- Hosting note: the IG will be published at `https://fhir.hisprwanda.org/ehr/`
  (the site for `fhir.hisprwanda.org`, with the IG in its `ehr/` folder).
  Phase 7 work.

### Before go-live

These names are provisional. Before the backend sends data to any other
system, decide the final names. If they differ, rename in this IG and in the
backend in one go (backend follow-up F1). After go-live the names are
permanent.

### Why prefixed profile ids

The base URL already contains `ehr`, so `.../StructureDefinition/patient`
would be unique. But many tools (HAPI servers, the validator with several IGs
loaded) store conformance resources by id. National IGs often use ids such as
`patient`. A prefix avoids clashes when the EHR's profiles are loaded next to
a country's profiles. The cost is a slightly longer URL.

### What stays the same

- The meaning of every system. Only the base and the profile names change.
- The deployment-scoped pattern: `{canonical}/sid/deployment/{deploymentId}/{kind}`.
- `NATIONAL_ID_SYSTEM` stays configurable. The URL under our base is only a
  placeholder default.

## Old → new

`OLD` = `https://fhir.eseni.hisp.tech`, `NEW` = `https://fhir.hisprwanda.org/ehr`.

### Package and IG

| Old | New |
|---|---|
| package / IG id `tech.hisp.eseni.fhir` | `org.hisprwanda.fhir.ehr` |
| IG name `EseniFhir` | `HispEhrImplementationGuide` |
| IG title `eSENI EMR FHIR Implementation Guide` | `HISP EHR FHIR Implementation Guide` |
| canonical `OLD` | `NEW` |

### Profiles

Each profile today has name = id = `Eseni<Type>` and URL
`OLD/StructureDefinition/Eseni<Type>`.

| Old name / id | New name | New id | New URL |
|---|---|---|---|
| EseniPatient | HispEhrPatient | hisp-ehr-patient | `NEW/StructureDefinition/hisp-ehr-patient` |
| EseniOrganization | HispEhrOrganization | hisp-ehr-organization | `NEW/StructureDefinition/hisp-ehr-organization` |
| EseniLocation | HispEhrLocation | hisp-ehr-location | `NEW/StructureDefinition/hisp-ehr-location` |
| EseniPractitioner | HispEhrPractitioner | hisp-ehr-practitioner | `NEW/StructureDefinition/hisp-ehr-practitioner` |
| EseniPractitionerRole | HispEhrPractitionerRole | hisp-ehr-practitioner-role | `NEW/StructureDefinition/hisp-ehr-practitioner-role` |
| EseniEncounter | HispEhrEncounter | hisp-ehr-encounter | `NEW/StructureDefinition/hisp-ehr-encounter` |
| EseniCondition | HispEhrCondition | hisp-ehr-condition | `NEW/StructureDefinition/hisp-ehr-condition` |
| EseniAllergyIntolerance | HispEhrAllergyIntolerance | hisp-ehr-allergy-intolerance | `NEW/StructureDefinition/hisp-ehr-allergy-intolerance` |
| EseniObservation | HispEhrObservation | hisp-ehr-observation | `NEW/StructureDefinition/hisp-ehr-observation` |
| EseniServiceRequest | HispEhrServiceRequest | hisp-ehr-service-request | `NEW/StructureDefinition/hisp-ehr-service-request` |
| EseniSpecimen | HispEhrSpecimen | hisp-ehr-specimen | `NEW/StructureDefinition/hisp-ehr-specimen` |
| EseniDiagnosticReport | HispEhrDiagnosticReport | hisp-ehr-diagnostic-report | `NEW/StructureDefinition/hisp-ehr-diagnostic-report` |
| EseniMedicationRequest | HispEhrMedicationRequest | hisp-ehr-medication-request | `NEW/StructureDefinition/hisp-ehr-medication-request` |
| EseniMedicationDispense | HispEhrMedicationDispense | hisp-ehr-medication-dispense | `NEW/StructureDefinition/hisp-ehr-medication-dispense` |
| EseniImmunization | HispEhrImmunization | hisp-ehr-immunization | `NEW/StructureDefinition/hisp-ehr-immunization` |
| EseniTask | HispEhrTask | hisp-ehr-task | `NEW/StructureDefinition/hisp-ehr-task` |

Possible later additions (Phase 2 or 3, only if you agree): an AuditEvent
profile (`hisp-ehr-audit-event`) and Bundle profiles for the push transaction
and the lab referral.

**Backend impact:** `profileUrl(name)` puts the name in the URL
(`libs/fhir/src/constants/profiles.ts:3-5`). With these names, the backend
must put the **id** in the URL. The simplest change: the values in `PROFILES`
become the ids (`'hisp-ehr-patient'`, ...).

### Extension

| Old | New |
|---|---|
| name EseniCaseStatus, id `case-status`, `OLD/StructureDefinition/case-status` | name HispEhrConditionCaseStatus, id `condition-case-status`, `NEW/StructureDefinition/condition-case-status` |

### CodeSystems

| Old | New |
|---|---|
| EseniLocalConcept, `OLD/CodeSystem/local-concept` | HispEhrLocalConcept, `NEW/CodeSystem/local-concept` |
| EseniWhoEml, `OLD/CodeSystem/who-eml` | HispEhrWhoEml, `NEW/CodeSystem/who-eml` |
| EseniVaccine, `OLD/CodeSystem/vaccine` | HispEhrVaccine, `NEW/CodeSystem/vaccine` |
| (none; bare codes today) | HispEhrConditionCaseStatus, `NEW/CodeSystem/condition-case-status` (NEW_CASE, OLD_CASE) |
| (none; bare codes today) | HispEhrConditionChronicity, `NEW/CodeSystem/condition-chronicity` (NEW, EXISTING, CHRONIC) |

The two new CodeSystems need a backend change to send a system with the codes
(today the extension sends `valueCode` only; a `code` has no system, so this
is a choice for Phase 2: keep `valueCode` and bind it to a ValueSet, or move to
`valueCoding`). See open question Q13.

### ValueSets

| Old | New |
|---|---|
| EseniConditionCodes, `OLD/ValueSet/eseni-condition-codes` | HispEhrConditionCodes, `NEW/ValueSet/condition-codes` |

### NamingSystems and identifier systems

| Old NamingSystem name | New name | Old system | New system |
|---|---|---|---|
| EseniNationalId | HispEhrNationalIdPlaceholder | `OLD/sid/national-id` | `NEW/sid/national-id` (default only) |
| EseniFacilityCode | HispEhrFacilityCode | `OLD/sid/facility-code` | `NEW/sid/facility-code` |
| EseniNationalFacilityId | HispEhrNationalFacilityId | `OLD/sid/national-facility-id` | `NEW/sid/national-facility-id` |
| EseniPractitionerLicence | HispEhrPractitionerLicence | `OLD/sid/practitioner-licence` | `NEW/sid/practitioner-licence` (default only) |
| EseniDeploymentIdentifiers | HispEhrDeploymentIdentifiers | `OLD/sid/deployment` | `NEW/sid/deployment` |

Deployment-scoped systems become
`https://fhir.hisprwanda.org/ehr/sid/deployment/{deploymentId}/{kind}`.

### Other names in backend output

These are not canonical URLs, but receivers see them:

| Where | Old | New |
|---|---|---|
| `CapabilityStatement.software.name` | `eSENI EMR` | `HISP EHR` |
| `CapabilityStatement.implementation.description` | `eSENI EMR FHIR API` | `HISP EHR FHIR API` |
| CapabilityStatement transaction documentation link | `OLD/exchange.html#lab-referral` | the IG page for lab referrals under `NEW` (page name fixed in Phase 5) |
| AuditEvent agent type text | `eSENI staff user` | `EHR staff user` |
| AuditEvent agent display | `eSENI user {id}` | `EHR user {id}` |
| AuditEvent `source.observer.display` | `eSENI {deploymentId}` | `HISP EHR {deploymentId}` |
| Internal push client id (appears in logs) | `eseni-outbox` | `ehr-outbox` |

Concept **codes** in some databases start with the brand name (for example
the vital sign concepts in `libs/fhir/src/terminology/vitals.ts:30-39`). They
are data, sent as `local-concept` codes. They are not renamed here. See open
question Q3.

## Backend files that must change

All paths are in `../emr-backend`. I have not changed any of them. The
same list is in [backend-follow-ups.md](backend-follow-ups.md) (F1).

### Constants and code (output changes)

- `libs/fhir/src/constants/canonical.ts` — `FHIR_CANONICAL_BASE`.
- `libs/fhir/src/constants/profiles.ts` — profile names → ids; `profileUrl`.
- `libs/fhir/src/mappers/condition.ts:14` — extension URL `case-status` →
  `condition-case-status`.
- `libs/fhir/src/mappers/capabilityStatement.ts:86-88` — software name and description.
- `apps/fhir/src/services/capability.ts:20` — documentation link.
- `libs/fhir/src/mappers/auditEvent.ts:46,55,119` — display texts.
- `apps/fhir/src/services/outbox/bundleAssembler.ts:62` — `eseni-outbox`.
- Comments only (no output change): `libs/fhir/src/bundle/transaction.ts:86,104`,
  `constants/canonical.ts:4`, `constants/identifiers.ts:4`,
  `mappers/observation.ts:126`, `parse/patient.ts:40`,
  `parse/referralBundle.ts:73`, `apps/fhir/src/services/referral/codeResolver.ts:9`,
  `libs/shared/src/guards/fhirAuth.ts:39`, `libs/shared/src/types/fhir/scope.ts:11`,
  `libs/shared/src/utils/smartScopes.ts:8`.

### Database (stored URLs)

- `apps/clinical-care/src/db/migrations/1795100000200-AddSystemAndVersionToConceptSource.ts:3`
  writes `OLD/CodeSystem/local-concept` and `OLD/CodeSystem/who-eml` into
  `concept_source.system`. This migration is not on `main` yet. If it has not
  run on any shared server, it can be edited before merge. If it has, a new
  migration must update the rows.
- `apps/clinical-care/src/db/seeds/seed-concept-sources.ts:20,35`.
- Any `person_identifier_type.system` or provider `licenseSystem` a deployment
  has set to an `OLD/...` URL (none in the seeds; check test servers).

### Configuration and docs

- `.env.example:75` — comment about the national id default.
- `libs/shared/src/dtos/user/provider.ts:42` — Swagger example.

### Machine-readable IG in the backend

- `fhir-ig/sushi-config.yaml` — id, canonical, name, title.
- `fhir-ig/input/fsh/profiles/Eseni*.fsh` (16 files) — names, ids, URLs.
- `fhir-ig/input/fsh/codesystems/LocalConcept.fsh`.
- `fhir-ig/input/fsh/namingsystems/Identifiers.fsh`.
- `fhir-ig/README.md`, `fhir-ig/input/fsh/README.md`, `fhir-ig/bruno/bruno.json`.
- Phase 8 proposes replacing this folder with a pinned package of this IG.

### Tests and fixtures

- `libs/fhir/src/tests/golden.ts:9,14` — test base URL `https://eseni.example/...`
  and national id system.
- `libs/fhir/src/tests/fixtures/**/*.expected.json` and `*.source.json` —
  51 files contain the old canonical (regenerate the golden files after the
  constant change).
- `libs/fhir/src/tests/bundle/transaction.spec.ts`, `parse.spec.ts`,
  `terminology/identifier.spec.ts`.
- `apps/fhir/src/tests/exchange.spec.ts`, `metadata.spec.ts`,
  `harness/demoData.ts`, `integration/clientRegistry.int-spec.ts`,
  `integration/referral.int-spec.ts`, `integration/resources.int-spec.ts`,
  `integration/outbox.int-spec.ts`, `integration/migrations.int-spec.ts`.
- Note: `transaction.ts:109` uses the canonical base to make `urn:uuid`
  values, so every expected transaction bundle changes. This is expected and
  harmless (the values are local to one bundle).

### Not changed

- The database function `eseni_generate_uid()`: internal, never sent.
- Folder and file names in the backend: internal.
