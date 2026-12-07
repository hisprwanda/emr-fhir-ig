Profile: HispEhrPatient
Parent: Patient
Id: hisp-ehr-patient
Title: "HISP EHR Patient"
Description: "A patient of the EHR (patient, person and person identifiers). The identifiers are the EHR uid, then every non-voided person identifier: the national id in the deployment's national id system, and other types in their own system or in a deployment-scoped system."
* ^status = #draft
* insert EhrResource
* identifier contains nationalId 0..1 MS
* identifier[nationalId] ^short = "National id, in the national id system of the deployment (NATIONAL_ID_SYSTEM)"
* identifier[nationalId].use = #official
* identifier[nationalId].type = $v2-0203#NI
* identifier[nationalId].system 1..1 MS
* identifier[nationalId].value 1..1 MS
* identifier ^short = "EHR uid, national id, and other person identifiers (use usual)"
* active 1..1 MS
* name 1..1 MS
* name ^short = "Official name, or text \"Unknown\" for an unknown person"
* name.use MS
* name.family MS
* name.given MS
* name.text MS
* telecom MS
* telecom ^short = "Up to three phones (the first is mobile), then email"
* gender 1..1 MS
* gender ^short = "unknown when the EHR's free-text gender cannot be mapped"
* birthDate MS
* deceased[x] MS
* deceased[x] ^short = "deceasedDateTime when the date is known, else deceasedBoolean true; never false"
* address 0..1 MS
* address ^short = "One address, mapped from the deployment's administrative levels (FHIR_ADDRESS_MAPPING); text holds every level"
