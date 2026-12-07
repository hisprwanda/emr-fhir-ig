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
| No definition could be found for URL value `.../sid/deployment/{deploymentId}/{kind}` | IG Publisher QA, every source identifier | These systems are made per deployment, so no resource can define each one. The pattern is described by the NamingSystem `deployment-identifiers`. |
| Unable to find `ImplementationGuide.definition.resource.description` | IG Publisher QA, examples | The examples have no one-line description yet. To do: add them in `sushi-config.yaml` (`resources`). |
| `searchform.html`: the html source is not well formed | IG Publisher QA | Comes from the template's search page, not from this guide. |

Last full build (IG Publisher 3.0.9): 0 errors, 256 warnings, 127 hints,
0 broken links. The report is `output/qa.html`.

The Publisher also prints a notice that `fhir.base.template` "is no longer
considered secure", pointing to the HL7 security notice of March 2026. That
notice is about installing FHIR packages with the plain npm client; this
build gets the template from the FHIR package server and never installs it
with npm. `1.0.0` is the latest version of the template.

The old brand name appears only in `scripts/import-fixtures.mjs`, which
replaces it in the backend's test fixtures. That code can go once the backend
uses the new names (follow-up F1).
