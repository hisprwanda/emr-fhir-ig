# Open questions

Things where the code, the existing FSH and the brief disagree, or where the
code is not clear. The IG will not guess: each one waits for an answer.
Paths are in `../emr-backend` (commit `db725e88`).

Status: **open** unless marked otherwise.

## Naming

**Q1. Canonical base. Answered (provisional), 2026-12-07.** Use
`https://fhir.hisprwanda.org/ehr` and package id `org.hisprwanda.fhir.ehr`
during development. The final names are decided before go-live
(naming-proposal.md, "Before go-live").

**Q2. Token endpoint path.** The brief says `/token`. The code serves
`POST {FHIR base}/auth/token`
(`apps/emr-gateway/src/controllers/fhir/smartToken.ts:28,43`), and the
discovery document says so too (`smartConfiguration.ts:28`). The IG will
document `/auth/token` unless you say otherwise.

**Q3. Concept codes that contain the brand name.** Some concept codes start
with the old brand name, for example the vital signs in
`libs/fhir/src/terminology/vitals.ts:30-39` and the demo concepts in
`apps/fhir/src/tests/harness/demoData.ts`. They are sent as
`local-concept` codes, so receivers see them. Are these real dictionary codes
in deployed databases? If yes, they are data and stay (the IG examples will
use neutral fake codes). If they are only test codes, the backend tests could
use neutral codes.

## Identifiers

**Q4. The national facility id system is fixed in the product namespace.**
`NATIONAL_FACILITY_SYSTEM = {base}/sid/national-facility-id`
(`libs/fhir/src/constants/identifiers.ts:19`), used for Organization and the
Task owner (`referralSender.ts`, `ownerIdentifier`; `referralReceiver.ts`,
`facilityFor`). But a national facility registry belongs to a country, like
the national id. Should it become configurable (like `NATIONAL_ID_SYSTEM`)?
The IG will mark it "planned" in the country guide (follow-up F3).

**Q5. Identifier kinds with underscores.** Person identifier types without
their own system get the kind `{type code in lower case}`
(`libs/fhir/src/terminology/identifier.ts:43`), for example
`insurance_card`. The fixed kinds use hyphens (`practitioner-role`). This is
allowed in a URL, but it is not consistent. Keep it (it is the data), or
change the rule before go-live?

**Q6. AuditEvent agent identifier system.** A SMART client is identified as
`{FHIR base URL}/smart-clients|{clientId}` (`libs/fhir/src/mappers/auditEvent.ts:35`).
This system follows the server address, not the canonical base. Intended?

## Search and API

**Q7. `_lastUpdated` is supported but not advertised.** It works on every
query-based type (`apps/fhir/src/queries/baseQuery.ts:118`), but
`SEARCH_PARAMS` lists it only for some (`apps/fhir/src/resources/handlers.ts:71-171`);
Organization, Location, Practitioner, PractitionerRole and AuditEvent do not
list it. Should the CapabilityStatement list it everywhere (follow-up F6)?

**Q8. No write scope in `scopes_supported`.** A lab referral transaction
needs create and update on Task, ServiceRequest, Specimen and Patient
(`apps/emr-gateway/src/controllers/fhir/resource.ts:71`,
`libs/shared/src/utils/smartScopes.ts:65`), but
`SMART_SCOPES_SUPPORTED` lists only read scopes (`smartConfiguration.ts:12-17`).
Which scopes should a partner facility ask for (for example
`system/Task.cu system/ServiceRequest.cu system/Specimen.cu system/Patient.cu`,
or `system/*.write`)?

**Q9. Task search is different from other searches.** It ignores unknown
parameters and `_lastUpdated`, and does not use `Prefer`
(`apps/fhir/src/resources/taskHandler.ts:64-80`). Other types answer 400 for
an unknown parameter. The IG will document this as it is, unless it is going
to change.

**Q10. `_include` is not supported.** The brief lists `_include`. The code
has no `_include` support (`apps/fhir/src/services/searchParams.ts:50`;
`search.ts:96` reads `included`, but no handler fills it). The IG will say "not
supported". Is that right?

## Resources

**Q11. Organization identifier with an empty code.** `health_facility.code`
is NOT NULL (`libs/shared/src/entities/facility/healthFacility.ts:25`), but
an empty string would give an identifier without a value. Can a facility code
be empty? If not, the profile can require the facility-code identifier.

**Q12. Encounter status.** Only `finished` and `in-progress` are sent
(`libs/fhir/src/mappers/encounter.ts:40`). What happens to a cancelled or
voided visit: is it filtered out by the query, or sent as `in-progress`?

**Q13. Condition case-status codes have no system.** The extension sends
`valueCode` `NEW_CASE` / `OLD_CASE` and `NEW` / `EXISTING` / `CHRONIC`
(`libs/fhir/src/mappers/condition.ts:23-35`). The IG can bind these codes to
new CodeSystems (naming-proposal.md). Keep `valueCode` with a binding, or move
to `valueCoding` with a system (backend change)?

**Q14. Specimen status.** Any specimen status other than `REJECTED` becomes
`available` (`libs/fhir/src/mappers/lab.ts:73-78`), including a sample that
may not be collected yet. Which specimen statuses exist in the EHR?

**Q15. Blood pressure as two panels.** Systolic and diastolic are stored as
two observations, so a receiver gets two panels (85354-9), each with one
value and one `not-asked` component (`libs/fhir/src/mappers/observation.ts:124-161`).
The IG will document this as a known limit. Agreed?

## Referrals

**Q16. A rejected referral is answered with `201 Created`.** The Task entry
of the transaction-response is always `201 Created` with a location; a
rejection is seen only by reading the Task
(`apps/fhir/src/services/referral/referralReceiver.ts`, `response()`).
Intended? (FHIR allows it, because the Task was created with status
`rejected`.)

**Q17. Task status `failed`.** `ReferralTaskStatus` includes `failed`
(`libs/fhir/src/mappers/task.ts:14`), but facility B never serves it
(`taskHandler.ts:172-187`). Facility A uses `failed` only for its own record
of a send that did not reach B. The IG will list B's statuses only:
requested (sent by A), accepted, rejected, in-progress, completed, cancelled.

**Q18. Patient and ServiceRequest response entries.** Every non-Task entry
of the transaction-response is `200 OK` without a location
(`referralReceiver.ts`, `response()`), even when B registered a new patient.
Senders must not rely on those entries. Agreed?

## Other

**Q19. Default deployment id.** When FHIR is off, the mapper context uses
deployment id `local` (`apps/fhir/src/services/config.ts`, `mapContext`).
Scripts run with FHIR off would produce `.../sid/deployment/local/...`
systems. Is any script output sent to other systems?
