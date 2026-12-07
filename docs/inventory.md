# Backend inventory (Phase 0)

This file lists what the HISP EHR backend does with FHIR today. It is the
source of facts for the Implementation Guide (IG). Every statement points to
the backend file it comes from.

- Backend: `../emr-backend`, branch `feat/fhir-exchange`, commit `db725e88`.
- Read on: 2026-12-07.
- Paths below are relative to `../emr-backend`.
- The old brand name still appears in backend URLs and file names. That is
  expected. The new names are proposed in [naming-proposal.md](naming-proposal.md).
- In this file, `{base}` means the current canonical base
  (`libs/fhir/src/constants/canonical.ts:8`), and `{dep}` means the
  deployment id (`FHIR_DEPLOYMENT_ID`).

## 1. Resource types

The FHIR API runs in the `fhir` service (`apps/fhir`). The gateway
(`apps/emr-gateway/src/controllers/fhir/`) is the only HTTP entry point. It
serves the API under `/fhir` (public base: `FHIR_BASE_URL`, or
`${BACKEND_URL}/fhir`, see `libs/shared/src/utils/fhirBaseUrl.ts`).

Profiles are named in `libs/fhir/src/constants/profiles.ts`. The profile URL
is `{base}/StructureDefinition/{name}` (`profiles.ts:3`). Search parameters
are in `SEARCH_PARAMS` (`apps/fhir/src/resources/handlers.ts:71`).

| Type | Current profile | Mapper | Search parameters (besides `_id`, `_count`, `_offset`) | Read | Search | In `$everything` | Transaction |
|---|---|---|---|---|---|---|---|
| Patient | `EseniPatient` | `mappers/patient.ts` | identifier, name, family, given, birthdate, gender, phone, _lastUpdated | yes | yes | yes (the focus) | accepted inside a lab referral only |
| Organization | `EseniOrganization` | `mappers/organization.ts` | identifier, name | yes | yes | yes, as `include` | sent in push and referral |
| Location | `EseniLocation` | `mappers/location.ts` | organization, name | yes | yes | yes, as `include` | sent in push |
| Practitioner | `EseniPractitioner` | `mappers/practitioner.ts` | identifier, name | yes | yes | yes, as `include` | sent in push |
| PractitionerRole | `EseniPractitionerRole` | `mappers/practitioner.ts` | practitioner, organization | yes | yes | no | no |
| Encounter | `EseniEncounter` | `mappers/encounter.ts` | patient, date, status, class, part-of, _lastUpdated | yes | yes | yes | sent in push |
| Condition | `EseniCondition` | `mappers/condition.ts` | patient, encounter, code, verification-status, _lastUpdated | yes | yes | yes | sent in push |
| AllergyIntolerance | `EseniAllergyIntolerance` | `mappers/allergyIntolerance.ts` | patient, clinical-status, _lastUpdated | yes | yes | yes | sent in push |
| Observation | `EseniObservation` | `mappers/observation.ts` | patient, encounter, category, code, date, based-on, status, _lastUpdated | yes | yes | yes | sent in push |
| ServiceRequest | `EseniServiceRequest` | `mappers/lab.ts` | patient, encounter, status, code, requisition, identifier, _lastUpdated | yes | yes | yes | sent in push; accepted inside a lab referral |
| Specimen | `EseniSpecimen` | `mappers/lab.ts` | patient, accession, _lastUpdated | yes | yes | yes | sent in referral; accepted inside a lab referral |
| DiagnosticReport | `EseniDiagnosticReport` | `mappers/lab.ts` | patient, encounter, based-on, status, code, _lastUpdated | yes | yes | yes | sent in push |
| MedicationRequest | `EseniMedicationRequest` | `mappers/medication.ts` | patient, encounter, status, code, _lastUpdated | yes | yes | yes | sent in push (when referenced) |
| MedicationDispense | `EseniMedicationDispense` | `mappers/medication.ts` | patient, status, prescription, _lastUpdated | yes | yes | yes | sent in push |
| Immunization | `EseniImmunization` | `mappers/medication.ts` | patient, date, status, vaccine-code, _lastUpdated | yes | yes | yes | sent in push |
| Task | `EseniTask` | `mappers/task.ts` | identifier, status | yes | yes | no | accepted (the lab referral) |
| AuditEvent | none | `mappers/auditEvent.ts` | date, patient, agent | yes | yes | no | no |

Notes:

- Mapper paths are under `libs/fhir/src/`.
- `$everything` order is `RESOURCE_ORDER` (`handlers.ts:174`).
- AuditEvent has no profile and no `meta.profile` (`handlers.ts:334-350`).
- Task search does not use the common parser. It reads only `identifier`,
  `status`, `_id`, `_count` and `_offset`, and ignores anything else
  (`apps/fhir/src/resources/taskHandler.ts:64-80`).
- Every interaction is read-only, except the transaction at the base
  (`apps/fhir/src/services/capability.ts:27`).
- There is no create, update, delete, history or vread.

### 1.1 HTTP routes

All in `apps/emr-gateway/src/controllers/fhir/`:

| Route | File | Notes |
|---|---|---|
| `GET /fhir/metadata` | `metadata.ts:37` | Public. CapabilityStatement. |
| `GET /fhir/.well-known/smart-configuration` | `smartConfiguration.ts:24` | Public. |
| `POST /fhir/auth/token` | `smartToken.ts:43` | Public. OAuth JSON, not FHIR. **The path is `/auth/token`, not `/token`.** |
| `POST /fhir` | `resource.ts:68` | Transaction. Lab referrals only. |
| `GET /fhir/Patient/{id}/$everything` | `resource.ts:84` | |
| `GET /fhir/AuditEvent[/{id}]` | `resource.ts:103,119` | Staff need the `FHIR_AUDIT_READ` permission. |
| `GET /fhir/{type}/{id}` | `resource.ts:135` | |
| `GET /fhir/{type}` | `resource.ts:151` | |
| `POST /fhir/{type}/_search` | `resource.ts:168` | Form body is merged into the query. |
| anything else under `/fhir` | `fallback.ts:23` | 404 as an OperationOutcome. |
| `/fhir-admin/...` | `admin.ts` | Internal admin API (targets, outbox, referrals, coverage, client registry lookup). Not part of the FHIR API. |

The whole API answers 404 when `FHIR_ENABLED` is not `true` (`fhirEnabled.guard`).

### 1.2 Search behaviour

From `apps/fhir/src/services/searchParams.ts` and `search.ts`:

- `_count`: default 20, maximum 100 (`searchParams.ts:46-47`). Larger values
  are lowered to 100, not refused.
- Paging uses `_offset` (not standard FHIR, but allowed). Links `self`,
  `next`, `previous` keep every other parameter (`search.ts:11-27`).
- `Bundle.total` is always filled (`libs/fhir/src/bundle/searchset.ts:31`).
- Comma inside one parameter = OR. Repeating a parameter = AND
  (`searchParams.ts:25-28`).
- Date prefixes: `eq ne ge le gt lt` (`searchParams.ts:4`). The precision of
  the value sets the range.
- Token: `system|code`, `|code`, `code`.
- Reference: `id`, `Type/id` or an absolute URL (last two parts are used).
- Modifiers: only `:exact` and `:contains` on string parameters
  (`searchParams.ts:163-170`). Any other modifier is an unknown parameter.
- An unknown parameter is a 400, unless the client sends
  `Prefer: handling=lenient`; then it is ignored (`searchParams.ts:137-197`).
- **`_include`, `_revinclude`, `_sort`, `_summary`, `_elements` are not
  supported.** A search for them is a 400 (or ignored when lenient).
  `search.ts:96` can add `include` entries, but no handler fills them today.
- `_lastUpdated` works on every type served by a query
  (`searchParams.ts:50`, `apps/fhir/src/queries/baseQuery.ts:118`), but the
  CapabilityStatement lists it only for some types. See
  [open-questions.md](open-questions.md) Q7.
- Results are sorted by last update, newest first
  (`apps/fhir/src/queries/baseQuery.ts:90`). There is no `_sort`.
- Content: JSON only. `_format` must be `json`, `application/fhir+json` or
  `application/json`; other `Accept` values get 406; non-JSON bodies get 415
  (form bodies only for `_search` and the token endpoint)
  (`libs/shared/src/interceptors/fhirContentType.ts`).
- Errors: one OperationOutcome with one `error` issue. HTTP status → issue
  code: 400 invalid, 401 login, 403 forbidden, 404 not-found, 406/415
  not-supported, 409 conflict, 410 deleted, 422 processing, 429 throttled,
  5xx exception (`libs/fhir/src/bundle/operationOutcome.ts`).
- 401 answers carry `WWW-Authenticate: Bearer realm="fhir"`
  (`libs/shared/src/guards/fhirAuth.ts:28-32`).

### 1.3 `Patient/$everything`

`apps/fhir/src/services/everything.ts`:

- Parameters: `_since`, `_count`, `_offset`. Anything else is a 400 (`:72-78`).
  `_type`, `start`, `end` are not supported.
- Returns a `searchset` Bundle: the Patient (`match`), then each chart type in
  `RESOURCE_ORDER`, oldest first inside a type (`match`), then the
  Practitioners, Organizations and Locations they refer to (`include`),
  sorted by reference (`:94-131`).
- `_since` limits chart resources to `_lastUpdated ge _since` (`:104`).
- Types the token may not search are left out, not refused (`:98`).
- At most 5000 rows per type (`:38`). Paging is over the whole list.
- A referral-only client gets 404 (`:90`).

### 1.4 CapabilityStatement

`libs/fhir/src/mappers/capabilityStatement.ts` and
`apps/fhir/src/services/capability.ts`:

- `kind = instance`, `status = active`, `format = [json]`, `fhirVersion = 4.0.1`.
- `software.name` and `implementation.description` contain the old brand name
  (`capabilityStatement.ts:86-88`).
- Every registered type: interactions `read`, `search-type`; its search
  parameters; Patient has operation `everything`
  (`http://hl7.org/fhir/OperationDefinition/Patient-everything`).
- `rest.interaction = transaction`, documented as "lab referrals only", with a
  link to `{base}/exchange.html#lab-referral` (`capability.ts:20`). **The IG
  must have a page at that address, or the backend must change the link.**
- `rest.security`: `cors: true`, service `SMART-on-FHIR`
  (`capabilityStatement.ts:103-118`). No `oauth-uris` extension, on purpose.

## 2. Fields each mapper fills

"Always" = every output has it. "Sometimes" = only when the source has the
data. "Never" = not sent. Checked against the mapper code and the golden
fixtures in `libs/fhir/src/tests/fixtures/<type>/*.expected.json`.

Every resource (except AuditEvent) always has:

- `id`: the 11-character `uid`, or a prefixed id (see section 4).
- `meta.profile`: one profile URL (`mappers/common.ts:25`).
- `meta.lastUpdated`: sometimes (when `updatedAt` is set). The referral Task
  sent by facility A has `meta.profile` only (`mappers/task.ts:46`).
- `identifier[0]`: the source identifier,
  `{use: secondary, system: {base}/sid/deployment/{dep}/{kind}, value: uid}`
  (`mappers/common.ts:38-48`).

Empty values are removed before sending (`compact`, `mappers/common.ts:64`).
No resource sends `text` (narrative).

### Patient (`mappers/patient.ts`)

| Element | Filled | Notes |
|---|---|---|
| identifier | always | source id (`patient`), then every non-voided person identifier, plus `person.nationalId` when no NATIONAL_ID row holds it; duplicates removed (`terminology/identifier.ts:62-86`) |
| identifier (national id) | sometimes | `use: official`, system = `NATIONAL_ID_SYSTEM`, type `v2-0203#NI` |
| identifier (other types) | sometimes | `use: usual`; system = the type's own `system`, else `{base}/sid/deployment/{dep}/{type code in lower case}`; type from `fhirTypeCode` (`v2-0203`) or text |
| active | always | |
| name | always | `{use: official, family, given[given, middle]}`; `{text: "Unknown"}` for an unknown person |
| telecom | sometimes | up to 3 phones (first is `use: mobile`), then email |
| gender | always | free text mapped to male/female/other, else `unknown` (`terminology/gender.ts`) |
| birthDate | sometimes | |
| deceasedDateTime / deceasedBoolean | sometimes | dateTime when a date is known, else `true`; never `false` |
| address | sometimes | one address, see section 3.3 |
| maritalStatus, contact, communication, generalPractitioner, managingOrganization, link, photo, multipleBirth | never | |

### Organization (`mappers/organization.ts`)

| Element | Filled | Notes |
|---|---|---|
| identifier | always | source id (`organization`); `use: usual` facility code (`{base}/sid/facility-code`) always; `use: official` national facility id (`{base}/sid/national-facility-id`) sometimes |
| active, name | always | |
| type | sometimes | text only |
| alias | sometimes | the facility title, when it differs from the name |
| address | sometimes | |
| telecom, partOf, contact | never | |

### Location (`mappers/location.ts`)

Three kinds: facility (id = facility uid), department (`dep-{uid}`), ward (`ward-{uid}`).

| Element | Filled | Notes |
|---|---|---|
| identifier | always | source id kind `facility`, `department` or `ward` |
| status | always | `active` or `inactive` |
| name | always | |
| description | sometimes | |
| mode | always | `instance` |
| physicalType | facility and ward | `location-physical-type#si` (facility), `#wa` (ward); none for a department |
| address | facility only, sometimes | |
| managingOrganization | always | the facility Organization |
| partOf | ward only | the facility Location |

### Practitioner (`mappers/practitioner.ts:49-81`)

| Element | Filled | Notes |
|---|---|---|
| identifier | always | source id (`practitioner`); licence sometimes: `use: official`, type `v2-0203#MD` text "Licence", system = the provider's `licenseSystem` or `{base}/sid/practitioner-licence`, `period.end` = licence expiry |
| active | always | |
| name | sometimes | official name |
| telecom | sometimes | one phone, email |
| gender | sometimes | only when the person has one |
| qualification, birthDate, address | never | |

### PractitionerRole (`mappers/practitioner.ts:91-116`)

| Element | Filled | Notes |
|---|---|---|
| id | always | `{providerUid}-{facilityUid}` |
| identifier | always | source id kind `practitioner-role`, value = the role id |
| active, practitioner, organization | always | |
| specialty | sometimes | text only |
| code, location, period, telecom | never | |

### Encounter (`mappers/encounter.ts`)

A visit is Encounter `visit-{uid}`; an encounter inside it is Encounter `{uid}`.

| Element | Visit | Encounter in a visit |
|---|---|---|
| identifier | always (kind `visit`) | always (kind `encounter`) |
| status | always: `finished` or `in-progress` | same, from the visit |
| class | always: `v3-ActCode#IMP` or `#AMB` | same |
| type | sometimes (visit type, text) | sometimes (encounter type, text) |
| subject | always | always |
| period | sometimes | sometimes |
| serviceProvider | always | always |
| diagnosis | sometimes (main = rank 1, secondary = rank 2) | never |
| hospitalization.dischargeDisposition | sometimes (text) | never |
| participant | never | sometimes (Practitioner) |
| location | never | sometimes (`Location/dep-{uid}`) |
| partOf | never | always (the visit) |

Only `finished` and `in-progress` are used. A cancelled visit is not handled
separately; see [open-questions.md](open-questions.md) Q12.

### Condition (`mappers/condition.ts`)

| Element | Filled | Notes |
|---|---|---|
| extension `{base}/StructureDefinition/case-status` | sometimes | sub-extensions `caseStatus` (valueCode `NEW_CASE` / `OLD_CASE`) and `chronicity` (valueCode `NEW` / `EXISTING` / `CHRONIC`) (`libs/shared/src/constants/visit.ts:20-29`) |
| identifier | always | kind `condition` |
| clinicalStatus | sometimes | `active`, always, except for a ruled-out diagnosis |
| verificationStatus | always | `confirmed`, or `refuted` for `RULED_OUT` |
| category | always | `condition-category#encounter-diagnosis` |
| code | always | see section 3.1 |
| subject | always | |
| encounter | sometimes | |
| onsetDateTime | sometimes | first diagnosed at |
| recordedDate | sometimes | |
| severity, bodySite, abatement, recorder, asserter, note | never | |

### AllergyIntolerance (`mappers/allergyIntolerance.ts`)

| Element | Filled | Notes |
|---|---|---|
| identifier | always | kind `allergy` |
| clinicalStatus | always | active / inactive / resolved (default active) |
| verificationStatus | always | `confirmed` |
| category | sometimes | medication / food / environment |
| criticality | sometimes | `high` for SEVERE or LIFE_THREATENING, else `low` |
| code | always | the allergen concept |
| patient | always | |
| onsetDateTime | sometimes | date only |
| recordedDate | sometimes | |
| note | sometimes | |
| reaction | sometimes | one reaction: `manifestation[0].text` and `severity` (LIFE_THREATENING becomes `severe`) |
| type, encounter, recorder | never | |

### Observation (`mappers/observation.ts`)

Three kinds: lab result (category `laboratory`), vital sign (`vital-signs`),
form answer (`survey`) (`:25-31`).

| Element | Filled | Notes |
|---|---|---|
| identifier | always | kind `observation` |
| basedOn | lab only | the ServiceRequest |
| status | always | `cancelled` (rejected), `final` (approved or verified; also every non-lab value), `preliminary` (lab not yet approved) |
| category | always | exactly one |
| code | always | see section 3.1 |
| subject | always | |
| encounter | sometimes | |
| effectiveDateTime | sometimes | observation time, else creation time |
| value[x] | sometimes | Quantity, integer, CodeableConcept, boolean, dateTime or string, by the concept data type (`:52-103`) |
| dataAbsentReason | when there is no value | `data-absent-reason#unknown` |
| interpretation | sometimes | lab with a numeric range: `v3-ObservationInterpretation` LL / L / N / H / HH |
| referenceRange | sometimes | lab with a normal range: low and/or high |
| note | sometimes | |
| specimen | sometimes | the first specimen of the lab order |
| component | blood pressure only | see below |
| hasMember, derivedFrom, performer, method, device | never | |

Blood pressure: a single systolic (LOINC 8480-6) or diastolic (8462-4) value
is sent as a blood pressure panel (85354-9). The value goes in its component.
The other component has `dataAbsentReason = not-asked`. `valueQuantity`,
`interpretation` and `referenceRange` are removed (`:124-161`).

Vital signs do **not** claim the HL7 vital signs profile in `meta.profile`.

### ServiceRequest (`mappers/lab.ts:34-67`)

| Element | Filled | Notes |
|---|---|---|
| identifier | always | kind `order` |
| requisition | sometimes | `{base}/sid/deployment/{dep}/requisition` |
| status | always | REQUESTED, SAMPLE_RECEIVED, RESULT_ENTERED, RECOLLECT_REQUESTED → `active`; VERIFIED, APPROVED → `completed`; REJECTED, CANCELLED → `revoked`; else `unknown` |
| intent | always | `order` |
| category | always | `SNOMED#108252007` "Laboratory procedure" |
| code | always | the lab test concept |
| subject | always | |
| encounter | sometimes | removed in a lab referral (`referralSender.ts`) |
| authoredOn | sometimes | |
| requester | sometimes | Practitioner |
| specimen | sometimes | |
| priority, reasonCode, note, performer | never | |

### Specimen (`mappers/lab.ts:69-111`)

| Element | Filled | Notes |
|---|---|---|
| identifier | always | kind `specimen` |
| accessionIdentifier | sometimes | `{base}/sid/deployment/{dep}/accession` |
| status | sometimes | `unsatisfactory` (REJECTED) or `available` |
| type | sometimes | text only |
| subject | sometimes | |
| request | sometimes | |
| collection.collectedDateTime, collection.collector | sometimes | |
| receivedTime, container, condition | never | |

### DiagnosticReport (`mappers/lab.ts:113-135`)

Same `id` as its ServiceRequest. It exists only for orders in RESULT_ENTERED,
VERIFIED or APPROVED.

| Element | Filled | Notes |
|---|---|---|
| identifier | always | kind `lab-report` |
| basedOn | always | its ServiceRequest |
| status | always | RESULT_ENTERED → `preliminary`; VERIFIED, APPROVED → `final` |
| category | always | `v2-0074#LAB` |
| code | always | the lab test concept |
| subject | always | |
| encounter | sometimes | |
| issued | sometimes | from the order's `updatedAt` |
| specimen, result | sometimes | |
| effective[x], performer, conclusion | never | |

### MedicationRequest (`mappers/medication.ts:186-236`)

| Element | Filled | Notes |
|---|---|---|
| identifier | always | kind `prescription-item` |
| status | always | PENDING, PARTIALLY_DISPENSED → `active`; DISPENSED → `completed`; OUT_OF_STOCK → `on-hold`; CANCELLED (or cancelled flag) → `cancelled` |
| intent | always | `order` |
| priority | sometimes | ROUTINE → routine, URGENT → urgent, EMERGENCY → asap, STAT → stat |
| medicationCodeableConcept | always | the drug concept codings, or text only (drug name, non-coded name, or "Unknown medication") |
| subject | always | |
| encounter, authoredOn, requester | sometimes | |
| reasonReference | sometimes | Condition |
| groupIdentifier | sometimes | `{base}/sid/deployment/{dep}/prescription` |
| dosageInstruction | sometimes | text, patientInstruction, timing code (`v3-GTSAbbreviation`), duration (UCUM), asNeeded, route (text), doseQuantity |
| dispenseRequest | sometimes | quantity, numberOfRepeatsAllowed |

### MedicationDispense (`mappers/medication.ts:238-276`)

| Element | Filled | Notes |
|---|---|---|
| identifier | always | kind `dispense-line` |
| status | always | `completed`, or `entered-in-error` when voided |
| medicationCodeableConcept | always | |
| subject | always | |
| context, performer, authorizingPrescription, quantity, whenHandedOver, dosageInstruction (text) | sometimes | |

### Immunization (`mappers/medication.ts:285-374`)

Only COMPLETED, NOT_DONE and REFUSED records are sent (`:279-283`).

| Element | Filled | Notes |
|---|---|---|
| identifier | always | kind `immunization` |
| status | always | `completed` or `not-done` |
| statusReason | when not done | text |
| vaccineCode | always | concept codings (if any) + `{base}/CodeSystem/vaccine` coding (if the vaccine has a code); text = vaccine name |
| patient | always | |
| encounter | sometimes | |
| occurrenceDateTime / occurrenceString | always | date, or the string `unknown` |
| primarySource | always | `false` for a historical record |
| reportOrigin, location | historical only | text / display only |
| manufacturer | sometimes | display only |
| lotNumber, expirationDate, site, route | sometimes | site and route as text |
| doseQuantity | sometimes | mL, only when done |
| performer | sometimes | |
| note | sometimes | notes and "Adverse reaction: ..." |
| reaction | sometimes | `{reported: true}` only |
| protocolApplied | sometimes | `doseNumberPositiveInt` only |

### Task (`mappers/task.ts`)

Two shapes:

1. **Sent by facility A** in a lab referral (`toReferralTask`, `:39-67`):
   identifier (kind `task`), basedOn (the ServiceRequests), status
   `requested`, `businessStatus.text = "sent"`, intent `order`, code
   `http://hl7.org/fhir/CodeSystem/task-code#fulfill`, focus (first
   ServiceRequest), for, authoredOn, requester (Organization), owner (a
   **logical** reference: `type: Organization`, `identifier` = national facility
   id or facility code, `display`).
2. **Served by facility B** for a received referral (`toFhirTask`, `:118-157`):
   identifier = B's source id + A's identifier (`use: official`); status
   (see section 6.2); statusReason (text) sometimes; basedOn, focus, for
   sometimes (none when rejected before anything was created); authoredOn,
   lastModified; requester (logical, from A's Organization, or
   `{display: "Unknown requester"}`); owner (B's Organization); output only
   when `completed`: `{type.text: report|result, valueReference}`.

### AuditEvent (`mappers/auditEvent.ts`)

No profile. `type = DCM#110100`, `subtype` = `restful-interaction` code
(`everything` is sent as `operation`), `action`, `recorded`, `outcome`
(0/4/8/12), `outcomeDesc = "HTTP {status}"`, one agent (SMART client by
identifier `{FHIR base URL}/smart-clients|{clientId}`, or staff as Practitioner
or display), `source.observer.display`, entities (the resource, the patient,
and the base64 query). The agent type text and the observer display contain
the old brand name (`:46,55,119`).

## 3. Code systems and identifier systems

### 3.1 How a concept becomes a CodeableConcept

`libs/fhir/src/terminology/codeableConcept.ts:30-54`:

- Standard codings first, in this order: LOINC, ICD-11 MMS, ATC, SNOMED CT,
  then any other system that has a `system` in `concept_source`.
- The local coding is always last: `{base}/CodeSystem/local-concept`,
  code = `concept.code`, display = concept name.
- `text` = concept name.

The mapping from local concepts to standard codes is a database table, filled
by CSV export, clinician review and import (`scripts/fhir/exportConceptMappings.ts`,
`importConceptMappings.ts`, `libs/fhir/src/terminology/mappingCsv.ts`).

### 3.2 Code systems

| System | Used for | Owner | Fixed or configurable |
|---|---|---|---|
| `{base}/CodeSystem/local-concept` | every coded element (local code) | product | fixed URL; the codes are per deployment (content not-present) |
| `{base}/CodeSystem/who-eml` | WHO EML drug and section codes | product | fixed; comes from `concept_source.system`, written by migration `apps/clinical-care/src/db/migrations/1795100000200-...ts:10` |
| `{base}/CodeSystem/vaccine` | vaccine codes (`vaccine.code`) | product | fixed URL; codes per deployment |
| `http://loinc.org` | lab tests, vital signs, BP panel | international | fixed |
| `http://id.who.int/icd/release/11/mms` | diagnoses | WHO | fixed |
| `http://www.whocc.no/atc` | drugs | WHO | fixed |
| `http://snomed.info/sct` | ServiceRequest category, mapped concepts | international | fixed |
| `http://unitsofmeasure.org` | quantities, durations | international | fixed |
| `http://terminology.hl7.org/CodeSystem/observation-category` | Observation.category | HL7 | fixed |
| `.../condition-clinical`, `.../condition-ver-status`, `.../condition-category` | Condition | HL7 | fixed |
| `.../allergyintolerance-clinical`, `.../allergyintolerance-verification` | AllergyIntolerance | HL7 | fixed |
| `.../v3-ActCode` | Encounter.class | HL7 | fixed |
| `.../v3-ObservationInterpretation` | Observation.interpretation | HL7 | fixed |
| `.../v3-GTSAbbreviation` | dosage timing code | HL7 | fixed |
| `.../v2-0203` | identifier types (NI, MR, MD, ...) | HL7 | fixed |
| `.../v2-0074` | DiagnosticReport.category | HL7 | fixed |
| `.../data-absent-reason` | Observation | HL7 | fixed |
| `.../location-physical-type` | Location | HL7 | fixed |
| `.../audit-entity-type`, `http://dicom.nema.org/resources/ontology/DCM`, `http://hl7.org/fhir/restful-interaction` | AuditEvent | HL7 / DICOM | fixed |
| `http://hl7.org/fhir/CodeSystem/task-code` | Task.code | HL7 | fixed |
| Condition case-status codes (`NEW_CASE`, `OLD_CASE`, `NEW`, `EXISTING`, `CHRONIC`) | Condition extension | product | sent as bare `valueCode`; no CodeSystem yet |
| any other `concept_source.system` | mapped concepts | depends | configurable per deployment (database) |

Local terminology helpers: UCUM table (`terminology/ucum.ts`), interpretation
(`terminology/interpretation.ts`), vital signs (`terminology/vitals.ts`). The
vital sign concept list in `vitals.ts:27-40` is keyed by concept codes that
start with the old brand name (data, see open question Q3).

### 3.3 Address

`terminology/address.ts`: `FHIR_ADDRESS_MAPPING` maps FHIR fields (`state`,
`district`, `city`, `line`, `postalCode`) to the deployment's administrative
levels. Default: `state=region,district=prefecture,city=commune,line=village`
(`apps/fhir/src/services/config.ts:13`). `Address.text` joins every level,
largest first, plus the country. Configurable per deployment.

### 3.4 Identifier systems

From `libs/fhir/src/constants/identifiers.ts` and the mappers.

| System | Owner | Fixed or configurable | Where |
|---|---|---|---|
| `{base}/sid/national-id` | country | **configurable**: `NATIONAL_ID_SYSTEM`; this URL is only the default placeholder | Patient |
| `{base}/sid/facility-code` | product | fixed | Organization, Task owner |
| `{base}/sid/national-facility-id` | country (the value) | **fixed today**, but the registry belongs to a country (see Q4) | Organization, Task owner |
| `{base}/sid/practitioner-licence` | country / licensing body | default only; a provider's `licenseSystem` overrides it | Practitioner |
| `{base}/sid/deployment/{dep}/{kind}` | product (pattern); deployment (the id) | pattern fixed; `{dep}` = `FHIR_DEPLOYMENT_ID`, `^[a-z0-9-]{3,40}$` (`config.ts:12`) | every resource |
| a `person_identifier_type.system` | whoever issues it | configurable per identifier type (database) | Patient |
| `{FHIR base URL}/smart-clients` | deployment | follows the server address | AuditEvent agent |

Deployment-scoped `kind` values used by the backend:

- Source identifiers (one per type): `patient`, `organization`, `facility`,
  `department`, `ward`, `practitioner`, `practitioner-role`, `visit`,
  `encounter`, `condition`, `allergy`, `observation`, `order`, `specimen`,
  `lab-report`, `prescription-item`, `dispense-line`, `immunization`, `task`.
- Other business identifiers: `requisition` (ServiceRequest.requisition),
  `accession` (Specimen.accessionIdentifier), `prescription`
  (MedicationRequest.groupIdentifier).
- Person identifier types without their own system: the type code in lower
  case (`terminology/identifier.ts:43`). Seeded codes: `national_id` (never
  used, it goes to the national system), `passport`, `mrn`, `insurance_card`,
  `driver_license`, `birth_cert`, `system_id`, `unique_patient_code`
  (`apps/users/src/db/migrations/1795100000101-...ts:4-13`). A deployment can
  add more. **These kinds contain underscores, the fixed kinds use hyphens.**
- Also `{base}/deployment/{dep}/{Type}/{id}` is used as the name of a UUID v5
  for `urn:uuid` fullUrls (`libs/fhir/src/bundle/transaction.ts:109`). It is
  not sent as a system.

Receivers must match on system and value together
(`fhir-ig/input/fsh/namingsystems/Identifiers.fsh:1-2`).

## 4. FHIR id rules

`libs/fhir/src/constants/ids.ts`:

- The 11-character `uid` is the FHIR id.
- When one FHIR type comes from more than one table, the secondary tables get
  a prefix: Encounter from a visit = `visit-{uid}`; Location from a department
  = `dep-{uid}`; Location from a ward = `ward-{uid}`.
- PractitionerRole id = `{providerUid}-{facilityUid}` (`mappers/practitioner.ts:84-89`).
- DiagnosticReport has the same id as its ServiceRequest (`mappers/lab.ts:113`).
- AuditEvent id = the log row id (digits) (`handlers.ts:345`).
- A received Task gets a new uid at facility B (`referralReceiver.ts`).
- Ids match `^[A-Za-z0-9\-.]{1,64}$`.

## 5. Authentication and access

### 5.1 SMART Backend Services (external systems)

- Discovery: `/.well-known/smart-configuration`
  (`apps/emr-gateway/src/controllers/fhir/smartConfiguration.ts`):
  `grant_types_supported: [client_credentials]`,
  `token_endpoint_auth_methods_supported: [private_key_jwt]`, algorithms
  `RS384`, `ES384`, capabilities `client-confidential-asymmetric`,
  `permission-v1`, `permission-v2`, `scopes_supported`: `system/*.read`,
  `system/*.rs`, `system/Patient.read`, `system/AuditEvent.read`.
- Token endpoint: `POST {FHIR base}/auth/token`
  (`apps/emr-gateway/src/controllers/fhir/smartToken.ts`). Form-encoded body, as SMART requires.
  `Cache-Control: no-store`. Rate limit: `SMART_TOKEN_RATE_LIMIT` per minute
  per IP (default 30); over the limit: 429 `slow_down`.
- Client assertion checks (`apps/users/src/services/smart/smartToken.ts`):
  `grant_type=client_credentials`; `client_assertion_type` =
  `urn:ietf:params:oauth:client-assertion-type:jwt-bearer`; `iss = sub =
  clientId`; `aud` = the exact token endpoint URL; signed RS384 or ES384 with a
  key from the client's inline JWKS or JWKS URL; `exp` at most 5 minutes after
  `iat`; `jti` required and used once only (stored until expiry).
- Errors: OAuth JSON `{error, error_description}`: `unsupported_grant_type`,
  `invalid_request`, `invalid_scope` (400), `invalid_client` (401),
  `temporarily_unavailable` (503).
- Granted scopes = the requested scopes the client is allowed
  (`allowedScopes`). None allowed → `invalid_scope`.
- Access token: HS256 JWT signed with `SMART_JWT_SECRET` (must differ from
  `JWT_SECRET`); `iss` and `aud` = FHIR base URL; `typ = smart-backend`;
  claims `scope`, `fac` (facility ids), `ro` (referral-only); lifetime =
  the client's `tokenTtlSeconds` (default 300 s,
  `libs/shared/src/entities/users/smartClient.ts:44`).
- Client registration: rows in `smart_client` (client id, name, JWKS or JWKS
  URL, allowed scopes, facility ids, referral-only flag, token lifetime,
  active). Key tool: `scripts/fhir/generateClientKeys.ts`; test token:
  `scripts/fhir/getToken.ts`.

### 5.2 Scopes

`libs/shared/src/utils/smartScopes.ts`:

- Forms: `system|user|patient` / `Type` or `*` / `read`, `write`, `*` or
  any of `cruds`. `read` = r+s, `write` = c+u+d.
- `patient/` scopes are parsed but never grant anything (`:77`).
- read needs `r`, search needs `s`, transaction needs `c` and `u` on each type.
- The transaction route needs write on Task, ServiceRequest, Specimen and
  Patient (`resource.ts:71`). **No write scope is listed in
  `scopes_supported`** (see Q8).

### 5.3 Facility scope

- Every query is limited to the caller's facility ids. An empty list is 403,
  never "all" (`apps/fhir/src/services/scopeFilter.ts`).
- SMART clients: the facilities in the token (`fac`). `x-facility-id` is ignored.
- Staff: the normal staff login (JWT), the command permission for the route,
  and **one facility in `x-facility-id`** (400 when missing). Staff get scope
  `user/*.*` (`fhirAuth.ts:81-109`).
- Referral-only clients (`ro`): may read and search only Task,
  ServiceRequest, DiagnosticReport and Observation
  (`apps/fhir/src/queries/common.ts:30-35`); other searches return an empty
  Bundle, other reads 404; Task search shows only the Tasks they sent
  (`taskHandler.ts:92`).

### 5.4 Audit

Every FHIR request is logged (`libs/shared/src/interceptors/fhirAudit.ts`,
`apps/fhir/src/services/auditWriter.ts`) and served as AuditEvent. Kept
`FHIR_AUDIT_RETENTION_DAYS` days (default 365, `auditPrune.ts`).

## 6. Exchange flows

### 6.1 Push (outbox)

Files: `apps/fhir/src/services/outbox/`.

- **Targets** (`libs/shared/src/entities/fhir/fhirTarget.ts`): kind
  `NATIONAL`, `FACILITY`, `CLIENT_REGISTRY`, `OTHER`; auth `NONE`,
  `SMART_BACKEND`, `BASIC`, `BEARER`; optional facility; `pushEnabled`.
- **Change capture** (`changeScanner.ts`, `scanSources.ts`): every
  `FHIR_SCAN_INTERVAL_MS` (default 60 s), read rows changed since a cursor per
  (target, event), looking back `FHIR_SCAN_OVERLAP_MS` (default 120 s).
  Advisory lock: only one instance scans. Unique key (target, event, uid,
  change stamp) drops repeats. Events: `VISIT_COMPLETED`, `LAB_RESULT_FINAL`,
  `DISPENSE_DONE`, `IMMUNIZATION_DONE`, `PATIENT_UPDATED`.
- **Bundle** (`bundleAssembler.ts`): built from the same handlers as reads, in
  the scope of the event's facility. Starts from the event's resources, then
  adds every referenced resource until closed; references that cannot be read
  keep only their display (or "Not shared"). Max 2000 resources.
  - PATIENT_UPDATED: Patient.
  - IMMUNIZATION_DONE: Patient, Immunization.
  - LAB_RESULT_FINAL: Patient, ServiceRequest, DiagnosticReport (if any), its Observations.
  - DISPENSE_DONE: Patient, every MedicationDispense line.
  - VISIT_COMPLETED: Patient, visit Encounter, its encounters, their Conditions
    and Observations, and the patient's AllergyIntolerances.
  - Plus referenced Organizations, Locations, Practitioners, MedicationRequests, and so on.
- **Transaction** (`libs/fhir/src/bundle/transaction.ts:95-147`): every entry
  is `PUT Type?identifier={system}|{uid}` (the source identifier, URL
  encoded). `fullUrl` = `urn:uuid:` + UUID v5. References inside the bundle
  are rewritten to these `urn:uuid` values. Local `id`, `meta.lastUpdated`,
  `meta.versionId` are removed. A reference outside the bundle is a build
  error. Sending the same bundle twice changes nothing.
- **Sending** (`outboxWorker.ts`, `fhirHttpClient.ts`): every
  `FHIR_PUSH_INTERVAL_MS` (10 s), up to `FHIR_PUSH_BATCH` (20) rows. POST to
  the target base with `Content-Type` and `Accept: application/fhir+json`.
  Success = 2xx and every response entry 2xx (`outboxWorker.ts:28-33`).
- **Ordering**: rows of one patient and target go in id order; a row waits
  while an older row of the same patient and target is not SENT
  (`outboxWorker.ts:127-132`).
- **Retries** (`backoff.ts`): network errors do not count, wait 30 s doubling
  up to 15 min. HTTP and auth errors count, wait 1 min doubling up to 6 h
  (±20 % jitter), and end in `DEAD` after `FHIR_PUSH_MAX_ATTEMPTS` (12). A
  401 from a SMART target renews the token once. A row stuck in SENDING is
  released after a 10-minute lease. Every attempt is logged in
  `fhir_delivery_log`.
- **Outbound SMART** (`clientAssertion.ts`, `targetAuth.ts`): we sign an
  RS384 / ES384 assertion (`iss = sub = clientId`, `aud` = target token URL)
  and cache the token until 30 s before expiry.

### 6.2 Lab referral

Files: `apps/fhir/src/services/referral/`, `libs/fhir/src/parse/referralBundle.ts`,
`libs/fhir/src/mappers/task.ts`, `apps/fhir/src/resources/taskHandler.ts`.

Facility A (sender), `referralSender.ts`:

1. Staff start it from the admin API (`POST .../fhir-admin/referrals`, `apps/emr-gateway/src/controllers/fhir/admin.ts:131`) with a lab
   request and a `FACILITY` target that has `remoteFacilityIdentifier`.
2. A makes the Task identifier once:
   `{base}/sid/deployment/{dep}/task|{new uid}`, and stores it.
3. A builds one transaction: Patient, its own Organization, the
   ServiceRequests (without `encounter`), their Specimens and the Task (see
   section 2). Same conditional-PUT form as push.
4. Task owner = `remoteFacilityIdentifier`: `system|value`, or a bare value
   in the national-facility-id system (`referralSender.ts`, `ownerIdentifier`).
5. A reads the Task id from the response entry's `location`
   (`Task/{id}`). No location → error.
6. On a network error the referral is `failed`; sending again with
   `retry: true` reuses the same Task identifier. A referral already sent
   gives 409.

Facility B (receiver), `referralReceiver.ts`:

1. Accepts `POST {base}` only when it is a lab referral: exactly one Task with
   intent `order`, with an identifier; at least one ServiceRequest; a Patient
   (from `Task.for`, or the only one); an owner that identifies the facility
   (`parse/referralBundle.ts`). Otherwise 422.
2. Finds the facility from the owner identifier (national facility id or
   facility code system, or no system). Not found → 422. Not in the caller's
   facilities → 403.
3. **Idempotency**: the same caller and the same Task identifier
   (`system|value`) returns the first answer again (`referralReceiver.ts`).
4. Rejects (status `rejected`, reasons in `statusReason`) when: the facility
   has no referral settings; an ordered test has no local lab test (codes
   tried: standard codes first, local code last, `codeResolver.ts`); the
   patient cannot be matched or registered; the lab request cannot be created.
5. Patient matching (`patientMatcher.ts`): national id first (with the
   client registry when it is on), then every identifier with a known system;
   else registers a new patient and keeps the sender's identifiers (unknown
   systems get a new identifier type `EXT_{hash}`).
6. Answer: always a `transaction-response`. The Task entry is
   `201 Created`, `location: Task/{uid}/_history/1`; every other entry is
   `200 OK` (no location). **A rejected referral is also 201**; the
   rejection is seen by reading the Task.

Task status (`mappers/task.ts:74-96`, `taskHandler.ts:172-187`):

| Lab request state at B | Task.status |
|---|---|
| referral rejected | `rejected` |
| CANCELLED | `cancelled` |
| REQUESTED, no order started | `accepted` |
| REQUESTED with an order past REQUESTED, or IN_PROGRESS | `in-progress` |
| VERIFIED, APPROVED, COMPLETED | `completed` |
| anything else | `accepted` |

With several lab requests, the least advanced one decides. `output` lists the
DiagnosticReports of APPROVED orders with results and their Observations.

Facility A polling (`referralPoller.ts`): every
`FHIR_REFERRAL_POLL_INTERVAL_MS` (5 min), A reads `Task/{id}` of each open
referral, stores status and reason. When `completed`, it reads the outputs,
their `result` and `hasMember` members and their `basedOn`, and enters the
results on its own orders as RESULT_ENTERED (A's staff still verify them).
Results are imported once.

### 6.3 Client registry

`apps/fhir/src/services/clientRegistry/`: `CLIENT_REGISTRY_MODE`
(`disabled` by default, or `fhir`) and `CLIENT_REGISTRY_TARGET`. Lookup is
`GET Patient?identifier={system}|{value}`; 0 matches = none, more than 1 =
error. Used by patient matching in referrals and by the admin lookup. Neither
setting is in `.env.example` (see backend follow-ups).

## 7. Gaps between the existing FSH and the mappers

Existing FSH: `fhir-ig/input/fsh/`. All profiles have `^status = #draft` and
use the profile name as id.

| # | Where | Gap |
|---|---|---|
| G1 | all profiles | No `MustSupport` anywhere. No identifier slices. No `meta.profile` rule. |
| G2 | `profiles/EseniPractitionerRole.fsh:8-9` | No `identifier 1..*`, but the mapper always sends one. |
| G3 | `profiles/EseniOrganization.fsh:8` | `identifier 2..*` holds only if `health_facility.code` is never empty (Q11). |
| G4 | `profiles/EseniCondition.fsh:11` | Binding to `EseniConditionCodes` (ICD-11 + local). Mapped codes from other systems (for example SNOMED) are allowed by `extensible`, but this is not written down. |
| G5 | `profiles/EseniCondition.fsh:23-33` | Extension `case-status` has no CodeSystem or ValueSet for its codes. Its id/URL `case-status` is generic. |
| G6 | `profiles/EseniCondition.fsh:14-21` | ValueSet id `eseni-condition-codes` carries the brand name. |
| G7 | `profiles/EseniObservation.fsh` | No rule for `value[x]` or `dataAbsentReason`, the BP component shape, or the single category. Vital signs do not claim the HL7 vital signs profile. |
| G8 | `profiles/EseniTask.fsh` | One profile for two shapes (sent and served). Owner is sent as a logical reference with an identifier; the profile does not say so. `businessStatus` and `output.type` text not described. Status values not bound to the referral subset. |
| G9 | `profiles/EseniEncounter.fsh` | `class`, `status` always filled but not required; status subset (`finished`, `in-progress`) not bound. |
| G10 | `profiles/EseniImmunization.fsh` | Only `identifier 1..*`. `occurrenceString = "unknown"` and the historical shape not described. |
| G11 | `profiles/EseniMedicationRequest.fsh`, `EseniMedicationDispense.fsh`, `EseniSpecimen.fsh`, `EseniServiceRequest.fsh`, `EseniDiagnosticReport.fsh`, `EseniAllergyIntolerance.fsh`, `EseniLocation.fsh`, `EseniPatient.fsh`, `EseniPractitioner.fsh` | Only cardinalities; fixed codes the mapper always uses (categories, intent, statuses) are not stated. |
| G12 | none | No profile for AuditEvent; no Bundle profiles for the push transaction or the lab referral. |
| G13 | `codesystems/LocalConcept.fsh` | No CodeSystem for the condition case-status codes (G5). |
| G14 | `namingsystems/Identifiers.fsh:65-76` | Lists only some `kind` values in text; misses `facility`, `department`, `ward`, `practitioner-role`, `lab-report`, `dispense-line`, `prescription-item`, `prescription`, `specimen`, `allergy`, `condition`, `immunization`, `task`, and the identifier-type kinds. |
| G15 | `sushi-config.yaml` | `FSHOnly: true`; no pages, no dependencies, no CapabilityStatement. |
