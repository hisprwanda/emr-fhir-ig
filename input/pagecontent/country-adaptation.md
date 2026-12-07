The EHR and this guide are the same in every country. A country adapts a
**deployment**, not the guide. This page lists what a country sets, and what
is planned.

### What a deployment sets today

| Setting | What it is | Where it shows |
|---|---|---|
| `FHIR_DEPLOYMENT_ID` | the name of the database; see [Identifiers](identifiers.html#deployment-scoped-identifiers) | every source identifier |
| `NATIONAL_ID_SYSTEM` | the URI of the national id, given by the national authority | `Patient.identifier` (official, type NI) |
| `FHIR_ADDRESS_MAPPING` | which EHR address level goes to `state`, `district`, `city`, `line` | `Patient.address`, `Organization.address` |
| identifier types (database) | the system URI of each person identifier type (passport, insurance, ...) | `Patient.identifier` |
| provider licence system (database) | the URI of the licensing body | `Practitioner.identifier` (official, MD) |
| concept mappings (database) | the standard codes of local concepts | every CodeableConcept, see [Terminology](terminology.html) |
| FHIR targets (database) | the servers the EHR pushes to, and their authentication | [Push exchange](push.html) |
| client registry | `CLIENT_REGISTRY_MODE`, `CLIENT_REGISTRY_TARGET` | [Client registry](client-registry.html) |

### Checklist for a new country

1. Get the national id system URI from the national authority. If there is
   none yet, agree one and record it.
2. Agree the address levels and set `FHIR_ADDRESS_MAPPING`.
3. Give each deployment its own deployment id (production and test copies
   apart).
4. Record the national facility id of each facility.
5. Set the system URI of each identifier type and of the licensing body.
6. Review the concept mappings with clinicians (export, review, import).
7. Register the national server as a FHIR target, and the national systems as
   SMART clients.
8. If the country has national FHIR profiles, check the EHR's resources
   against them (see below).

### Country packs (planned)

A **country pack** would be a small IG that depends on this one and adds what
a country owns: its NamingSystems, its address rules, its value sets, and
profiles that check national rules on top of these. Nothing in this guide
needs to change for that. No country pack exists yet.

### Planned

- The national facility id system configurable per country (today it is fixed).
- Claiming national profiles in `meta.profile` next to this guide's.
