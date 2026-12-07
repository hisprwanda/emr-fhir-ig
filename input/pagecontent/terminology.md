### Local codes always travel with standard codes

The EHR keeps its own concept dictionary. Each concept has a **local code**,
and may be mapped to standard codes. Every coded element made from a concept
is sent as:

1. the **standard codings** first, in this order: LOINC, ICD-11 MMS, ATC,
   SNOMED CT, then any other mapped system;
2. **always** one coding in the
   [local concept system](CodeSystem-local-concept.html)
   (`https://fhir.hisprwanda.org/ehr/CodeSystem/local-concept`) with the local
   code and name;
3. `text` = the concept name.

```json
"code": {
  "coding": [
    { "system": "http://loinc.org", "code": "2345-7", "display": "Glucose [Mass/volume] in Serum or Plasma" },
    { "system": "https://fhir.hisprwanda.org/ehr/CodeSystem/local-concept", "code": "DEMOGLU001", "display": "Glycémie" }
  ],
  "text": "Glycémie"
}
```

So a receiver always has the original local meaning, even when no standard
code exists yet. Local codes are defined by each deployment: a local code is
only meaningful together with the deployment that sent it. Names are in the
language of the deployment (often French).

| System | Used for |
|---|---|
| `http://loinc.org` | lab tests, vital signs |
| `http://id.who.int/icd/release/11/mms` | diagnoses |
| `http://www.whocc.no/atc` | medicines |
| `http://snomed.info/sct` | mapped concepts; the lab order category |
| `https://fhir.hisprwanda.org/ehr/CodeSystem/who-eml` | WHO Essential Medicines List codes |
| `https://fhir.hisprwanda.org/ehr/CodeSystem/vaccine` | the EHR vaccine list |
| `http://unitsofmeasure.org` (UCUM) | units |
| HL7 code systems | statuses, categories, interpretation, identifier types |

### The concept mapping workflow

The mapping from local concepts to standard codes is data. Each deployment
reviews it:

1. **Export** the concepts and their current mappings to a CSV file. The
   export proposes a LOINC code for known vital signs.
2. **Review**: a clinician checks every line and fills in or corrects the
   standard codes.
3. **Import** the reviewed CSV. The EHR stores the mappings; from then on
   they are sent with every record.

A coverage report shows which concepts are not mapped yet.

### Vital signs

An observation is a **vital sign** (category `vital-signs`) when its concept
is on the EHR's vital sign list or is mapped to a LOINC vital sign code
(heart rate 8867-4, respiratory rate 9279-1, body temperature 8310-5, oxygen
saturation 2708-6 / 59408-5, height 8302-2, weight 29463-7, BMI 39156-5,
head circumference 9843-4, blood pressure 85354-9 / 8480-6 / 8462-4).

**Blood pressure.** The EHR stores systolic and diastolic as two separate
values. FHIR R4 requires them to be components of a blood pressure panel. So
each one is sent as its own panel (LOINC 85354-9) with the value in its
component, and the other component marked `dataAbsentReason = not-asked`. A
receiver gets two panels for one measurement.
[Example](Observation-Obs00000010.html).

Vital signs do not claim the HL7 vital signs profile in `meta.profile`, but
they follow it.

### Lab results

- Numeric results are `valueQuantity` with a UCUM code when the unit is
  known; an unknown unit is kept as text only (`unit` without `code`).
- **Reference range**: `referenceRange.low` / `.high` from the normal range.
- **Interpretation**, from the ranges of the test
  ([v3-ObservationInterpretation](https://terminology.hl7.org/CodeSystem-v3-ObservationInterpretation.html)):

  | Code | When |
  |---|---|
  | `LL` | below the critical low limit |
  | `HH` | above the critical high limit |
  | `L` | below the normal range |
  | `H` | above the normal range |
  | `N` | inside the normal range |

  No interpretation when the test has no range.
- **Status**: `preliminary` until the result is approved, then `final`;
  `cancelled` when rejected.

[Example: a high result](Observation-Obs00000007.html) ·
[Example: a critical low result](Observation-Obs00000008.html).

### Values by data type

| Concept data type | FHIR value |
|---|---|
| numeric | `valueQuantity` (or `valueInteger` for whole numbers of an integer concept) |
| coded | `valueCodeableConcept` (local + standard codings) |
| boolean, yes/no | `valueBoolean` (yes, oui, true, 1 / no, non, false, 0) |
| date, date-time | `valueDateTime` |
| text and anything else | `valueString` |
| no value | `dataAbsentReason = unknown` |

A value that does not fit its data type is sent as `valueString`.

### Gender

The EHR stores gender as free text. It is mapped to FHIR
AdministrativeGender: `male` (male, m, masculin, homme, h), `female` (female,
f, feminin, femme), `other` (other, autre), else `unknown`. Accents and case
are ignored.

### Units

Free-text units are mapped to UCUM with a fixed table (for example `mg/dl` →
`mg/dL`, `mmhg` → `mm[Hg]`, `°c` → `Cel`, `bpm` → `/min`). A unit stored with
its own UCUM code uses that code.
