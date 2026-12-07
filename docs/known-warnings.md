# Known warnings

The build must have 0 errors (SUSHI, IG Publisher QA, and
`make validate-examples`). These warnings are left on purpose.

| Warning | Where | Why it stays |
|---|---|---|
| `dom-6`: a resource should have narrative | every example and definition, in `make validate-examples` | The EHR sends no narrative (see API, Formats). The IG Publisher adds narrative to the published copies. |
| A definition for CodeSystem `.../CodeSystem/local-concept` could not be found / code not checked | every local coding | The local concept system is `content = not-present`: its codes are defined by each deployment, not by this guide. |
| None of the codings are in the value set `IdentifierType` | `Patient.identifier` (national id, type NI); NamingSystem `national-id` | The binding is extensible; NI is the right v2-0203 code, the R4 value set is just narrower. |
| All observations should have a performer | Observation examples without a performer | The EHR has no performer for these observations; this is a best-practice hint only. |
| No code provided from `ParticipationRoleType` | `AuditEvent.agent.type` | The EHR describes the agent in text only. AuditEvent has no profile in this guide. |
| Multiple potential matches for a code system URL | definitions | Several packages carry the same HL7 code system; the validator picks one. |

The full IG Publisher QA report (`output/qa.html`) has not been reviewed yet
on a local machine: the build needs the template to be trusted once (see
README). CI trusts it with `IG_TRUST_TEMPLATE=1`.

The old brand name appears only in `scripts/import-fixtures.mjs`, which
replaces it in the backend's test fixtures. That code can go once the backend
uses the new names (follow-up F1).
