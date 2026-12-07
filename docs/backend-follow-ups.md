# Backend follow-ups

Changes the backend (`../emr-backend`) needs so that it matches this IG. This
repository never changes the backend: each item is for you to have done
there. Phase 8 turns this list into a plan.

Status: **open** unless marked otherwise.

## F1. Rename to the confirmed names (before FHIR goes live anywhere)

Names confirmed for development (provisional): canonical base
`https://fhir.hisprwanda.org/ehr`, package id `org.hisprwanda.fhir.ehr`. They
may change once more before go-live; if so, the backend renames again in one
go. See [naming-proposal.md](naming-proposal.md). The
file-by-file list is in its section "Backend files that must change". In
short:

- `libs/fhir/src/constants/canonical.ts`: new canonical base.
- `libs/fhir/src/constants/profiles.ts`: profile ids; put the id in the URL.
- `libs/fhir/src/mappers/condition.ts:14`: extension URL.
- `libs/fhir/src/mappers/capabilityStatement.ts:86-88`, `auditEvent.ts:46,55,119`,
  `apps/fhir/src/services/outbox/bundleAssembler.ts:62`: neutral display texts.
- Concept source systems stored by migration
  `apps/clinical-care/src/db/migrations/1795100000200-...ts` and the seed
  `seed-concept-sources.ts` (edit before merge if never run on a shared
  server; else add a migration that updates `concept_source.system`).
- `fhir-ig/`, `.env.example:75`, `libs/shared/src/dtos/user/provider.ts:42`.
- Regenerate the golden fixtures and update the tests listed in the proposal.

This must ship before any data is sent to another system. After that the
names can never change.

## F2. Fix the CapabilityStatement documentation link

`apps/fhir/src/services/capability.ts:20` links to
`{old base}/exchange.html#lab-referral`. After Phase 5 the page will be
`{new base}/lab-referral.html`. Update the link in the same change as F1, or
when the page name is final.

## F3. Make the national facility id system configurable (planned)

Today it is fixed in the product namespace
(`libs/fhir/src/constants/identifiers.ts:19`). A country's facility registry
should be able to supply its own system, like `NATIONAL_ID_SYSTEM`. Used in
`mappers/organization.ts`, `referralSender.ts` (`ownerIdentifier`) and
`referralReceiver.ts` (`facilityFor`). The country guide will mark this
"planned". See open question Q4.

## F4. Extra `meta.profile` claims for national profiles (planned)

`meta()` sends exactly one profile (`libs/fhir/src/mappers/common.ts:25`). A
country with its own profiles needs a way to add its profile URLs per type,
but only after the output validates against that country's IG. The country
guide will mark this "planned".

## F5. Add write scopes to the SMART discovery document

`SMART_SCOPES_SUPPORTED` (`apps/emr-gateway/src/controllers/fhir/smartConfiguration.ts:12-17`)
lists read scopes only, but the referral transaction needs write on Task,
ServiceRequest, Specimen and Patient. Add the scopes a partner facility should
request. See open question Q8.

## F6. List `_lastUpdated` for every type in the CapabilityStatement

It works for every query-based type, but `SEARCH_PARAMS`
(`apps/fhir/src/resources/handlers.ts:71-171`) lists it only for some. Add it
to Organization, Location, Practitioner, PractitionerRole (and AuditEvent if
supported). See open question Q7.

## F7. Document the client registry settings

`CLIENT_REGISTRY_MODE` and `CLIENT_REGISTRY_TARGET`
(`apps/fhir/src/services/clientRegistry/clientRegistryProvider.ts`) are not
in `.env.example`.

## F8. Validate against a pinned release of this IG

`scripts/fhir/validate.sh` builds the local `fhir-ig/` folder with SUSHI and
validates against it. After this IG has a release, it should load the pinned
package instead. Details in Phase 8.

## F9. Align the validator version

The backend pins the HL7 validator 7.0.6
(`scripts/fhir/downloadValidator.sh:7`). The current release is 7.0.9. Both
repositories should use the same version (see plan.md, D5).

## F10. Neutral wording in comments

Comments that use the old brand name (listed in naming-proposal.md, "Comments
only"). No output change. Low priority.

## F11. Align the served CapabilityStatement with the IG

The IG's CapabilityStatement (`input/capabilities/CapabilityStatement-hisp-ehr-server.json`,
made by `scripts/make-capability.mjs`) has the same resources, interactions,
search parameters and operation as the backend's `/metadata`. Differences the
backend should take over (`libs/fhir/src/mappers/capabilityStatement.ts`,
`apps/fhir/src/services/capability.ts`):

- `instantiates` = `https://fhir.hisprwanda.org/ehr/CapabilityStatement/hisp-ehr-server`
  (the served one is `kind = instance`; the IG one is `kind = capability`).
- `software.name` "HISP EHR" (see F1).
- `rest.documentation`, `rest.security.description` and the
  `$everything` operation documentation.
- The transaction documentation link to `{canonical}/lab-referral.html` (F2).
- `_lastUpdated` for every type (F6).
