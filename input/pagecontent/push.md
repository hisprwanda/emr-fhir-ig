The EHR can **push** records to another FHIR server, for example a national
health information exchange. Pushing is switched on per target by an
administrator.

### What is sent, and when

A change scanner runs every minute (configurable). It finds records that
changed and turns each event into an **outbox** row. A delivery worker then
sends the outbox rows.

| Event | When | What the transaction holds |
|---|---|---|
| `PATIENT_UPDATED` | a patient's details change | Patient |
| `VISIT_COMPLETED` | a visit is completed | Patient, the visit Encounter, its encounters, their Conditions and Observations, the patient's AllergyIntolerances |
| `LAB_RESULT_FINAL` | a lab result is final | Patient, ServiceRequest, DiagnosticReport, its Observations |
| `DISPENSE_DONE` | medicines are dispensed | Patient, every MedicationDispense line |
| `IMMUNIZATION_DONE` | a vaccination is recorded | Patient, Immunization |

The worker adds every resource these refer to (Organization, Location,
Practitioner, MedicationRequest, ...) until nothing is missing. A reference
the EHR cannot share keeps only its `display` (or "Not shared"), so the
receiver never gets a reference it cannot resolve. A transaction holds at most
2000 resources.

### Conditional upsert by identifier

Each push is one **transaction** Bundle. Every entry is a conditional update
on the resource's [source identifier](identifiers.html#the-source-identifier):

```json
{
  "fullUrl": "urn:uuid:4f5c...",
  "resource": { "resourceType": "Patient", "identifier": [ ... ], ... },
  "request": {
    "method": "PUT",
    "url": "Patient?identifier=https%3A%2F%2Ffhir.hisprwanda.org%2Fehr%2Fsid%2Fdeployment%2Fdemo-hospital%2Fpatient%7CPat00000001"
  }
}
```

- The EHR removes its own `id` and `meta.lastUpdated`; the receiver keeps its
  own ids.
- References between resources of the bundle use their `urn:uuid` full URLs.
- **Sending the same bundle twice changes nothing.** The first time creates
  the resources, the second time updates them with the same content.

Examples: [patient updated](Bundle-transaction-patient-updated.html),
[patient history](Bundle-transaction-patient-history.html),
[facility and locations](Bundle-transaction-facility-locations.html).

### Order

Rows of the same patient and target are sent **in order**: a row waits while
an older row of the same patient is not yet sent. Different patients go in
parallel. So a receiver sees a patient's changes in the order they happened.

### Retries

| What went wrong | What the EHR does |
|---|---|
| Network error (no answer, timeout) | Normal for an offline site. Tries again after 30 s, doubling up to 15 min. Does not count as an attempt. |
| HTTP error, or a transaction-response with an entry that is not 2xx | Counts as an attempt. Tries again after 1 min, doubling up to 6 h (±20 %). After 12 attempts (configurable) the row is **dead** and an administrator must look at it. |
| `401` from a SMART target | Gets a new token and tries once more at once. |
| The sender crashed while sending | The row is sent again after 10 minutes. |

Every attempt is logged. Administrators can see the outbox and retry dead rows.

### What the receiving server must support

- `POST [base]` with a `transaction` Bundle, processed atomically.
- Conditional update: `PUT [type]?identifier=system|value`, creating the
  resource when there is no match (update-as-create).
- `urn:uuid` full URLs and references to them inside the transaction.
- An answer: a `transaction-response` with a 2xx status for every entry.
- FHIR R4 JSON (`application/fhir+json`).
- One of these authentications: none, HTTP Basic, a fixed bearer token, or
  SMART Backend Services (the EHR signs an `RS384` / `ES384` client assertion
  and caches the token until 30 s before it expires).
- Accept resources with elements it does not use. The EHR's resources claim
  this guide's profiles in `meta.profile`; the receiver does not need to load
  them, but may validate against them.

See also [Conformance expectations](conformance.html).
