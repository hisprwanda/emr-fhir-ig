Profile: HispEhrObservation
Parent: Observation
Id: hisp-ehr-observation
Title: "HISP EHR Observation"
Description: """A lab result (category laboratory), a vital sign (vital-signs) or a form answer (survey).

A single systolic (LOINC 8480-6) or diastolic (8462-4) reading is sent as a blood pressure panel (85354-9): the value is in its component, and the other component has dataAbsentReason not-asked. An observation without a value has dataAbsentReason unknown."""
* ^status = #draft
* insert EhrResource
* basedOn 0..1 MS
* basedOn only Reference(HispEhrServiceRequest)
* basedOn ^short = "Lab results only: the lab order"
* status MS
* status from HispEhrObservationStatus (required)
* status ^short = "preliminary: lab result not yet approved; final: approved or verified lab result, and every vital sign or form answer; cancelled: rejected"
* category 1..1 MS
* category from HispEhrObservationCategory (required)
* code MS
* insert LocalConceptCoding(code, 1)
* subject 1..1 MS
* subject only Reference(HispEhrPatient)
* encounter MS
* encounter only Reference(HispEhrEncounter)
* effective[x] only dateTime
* effective[x] MS
* value[x] only Quantity or integer or CodeableConcept or boolean or dateTime or string
* value[x] MS
* valueQuantity.system MS
* valueQuantity.code MS
* dataAbsentReason MS
* interpretation 0..1 MS
* interpretation ^short = "Lab results with a numeric range: LL, L, N, H or HH"
* note MS
* specimen MS
* specimen only Reference(HispEhrSpecimen)
* referenceRange 0..1 MS
* referenceRange.low MS
* referenceRange.high MS
* component MS
* component ^short = "Blood pressure only: systolic and diastolic"
* component.value[x] only Quantity
