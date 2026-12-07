### The canonical URL is a name, not a server

Every profile, code system, value set and identifier system of this guide
starts with the **canonical base**:

```
https://fhir.hisprwanda.org/ehr
```

It is a permanent **name**. It does not say where any server is. It is the
same for every deployment, in every country, and is never configured. A
deployment's API runs at its own address (`[base]`), which is something else.

> The canonical base is provisional while the API is in development. Once
> the EHR has sent data to another system with a name, that name never
> changes.

### Always match on system and value

An identifier value is unique only inside its system. Two deployments can
both have a patient with MRN `MRN-55`. So a receiver must **always** compare
`system` and `value` together, never the value alone.

### Fixed systems and configurable systems

| System | Who owns it | Fixed or configurable |
|---|---|---|
| `https://fhir.hisprwanda.org/ehr/sid/deployment/{deploymentId}/{kind}` | the EHR (the pattern) and the deployment (the id) | pattern fixed, see below |
| `https://fhir.hisprwanda.org/ehr/sid/facility-code` | the EHR | fixed |
| `https://fhir.hisprwanda.org/ehr/sid/national-facility-id` | the country's facility registry (the values) | fixed today; configurable per country is planned |
| national id system | the country's national id authority | **configurable** per deployment (`NATIONAL_ID_SYSTEM`); `https://fhir.hisprwanda.org/ehr/sid/national-id` is only a default placeholder |
| licence system | the licensing body | per provider (`licenseSystem`); `https://fhir.hisprwanda.org/ehr/sid/practitioner-licence` is only the default |
| other identifier types (passport, insurance card, ...) | the issuer | per identifier type (database); without one, a deployment-scoped system is used |

All are described as [NamingSystems](artifacts.html#terminology-naming-systems).

### Deployment-scoped identifiers

Ids that only mean something inside one EHR database use:

```
https://fhir.hisprwanda.org/ehr/sid/deployment/{deploymentId}/{kind}
```

**The deployment id is the name of the database the records come from.**

- It is the same forever for one database, also after the database moves to
  another server or another country.
- It is different for every other database, **including test copies**. A
  copy of production data for testing must get its own deployment id, or its
  test records would look like the real ones.
- It is set with `FHIR_DEPLOYMENT_ID`: 3 to 40 characters, lower case
  letters, digits and hyphens (`^[a-z0-9-]{3,40}$`).
- A cloud instance that serves many facilities has one deployment id. A
  self-hosted facility has its own.

`kind` says what the id is:

| Kind | Used in |
|---|---|
| `patient`, `organization`, `facility`, `department`, `ward`, `practitioner`, `practitioner-role`, `visit`, `encounter`, `condition`, `allergy`, `observation`, `order`, `specimen`, `lab-report`, `prescription-item`, `dispense-line`, `immunization`, `task` | the **source identifier** of each resource (below) |
| `requisition` | `ServiceRequest.requisition` |
| `accession` | `Specimen.accessionIdentifier` |
| `prescription` | `MedicationRequest.groupIdentifier` |
| an identifier type code in lower case, for example `mrn`, `passport`, `insurance_card` | person identifiers whose type has no system of its own |

### The source identifier

Every resource the EHR sends has, as its first identifier, its EHR id in a
deployment-scoped system:

```json
{
  "use": "secondary",
  "system": "https://fhir.hisprwanda.org/ehr/sid/deployment/demo-hospital/patient",
  "value": "Pat00000001"
}
```

This is how a receiver recognises the same record when it comes again: the
[push exchange](push.html) updates with
`PUT Patient?identifier={system}|{value}`.

### FHIR ids

- The FHIR `id` is the EHR's 11-character `uid`.
- When one FHIR type is made from more than one EHR table, the other tables
  get a prefix, so ids never collide:

  | FHIR type | From | id |
  |---|---|---|
  | Encounter | a visit | `visit-{uid}` |
  | Encounter | an encounter inside a visit | `{uid}` |
  | Location | a facility | `{uid}` of the facility |
  | Location | a department | `dep-{uid}` |
  | Location | a ward | `ward-{uid}` |
  | PractitionerRole | a provider at a facility | `{providerUid}-{facilityUid}` |
  | DiagnosticReport | a lab order with results | the same id as its ServiceRequest |
  | AuditEvent | the access log | the log row number |

- An id is only valid on the server that served it. When the EHR pushes data,
  it removes ids and the receiver assigns its own. Use the identifiers to
  match records, not the ids.
