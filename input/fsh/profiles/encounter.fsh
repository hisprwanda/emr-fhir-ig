Profile: HispEhrEncounter
Parent: Encounter
Id: hisp-ehr-encounter
Title: "HISP EHR Encounter"
Description: "A visit (id visit-{uid}) or an encounter inside a visit (id {uid}, partOf the visit). A visit carries the diagnoses and the discharge outcome; an encounter carries the provider and the department."
* ^status = #draft
* insert EhrResource
* identifier[source] ^short = "EHR uid; kind visit or encounter"
* status MS
* status from HispEhrEncounterStatus (required)
* class MS
* class from HispEhrEncounterClass (required)
* type 0..1 MS
* type ^short = "Visit type or encounter type, as text"
* subject 1..1 MS
* subject only Reference(HispEhrPatient)
* period MS
* serviceProvider 1..1 MS
* serviceProvider only Reference(HispEhrOrganization)
* diagnosis MS
* diagnosis ^short = "Visits only: main (rank 1) and secondary (rank 2) diagnoses"
* diagnosis.condition only Reference(HispEhrCondition)
* diagnosis.rank 1..1 MS
* hospitalization.dischargeDisposition MS
* hospitalization.dischargeDisposition ^short = "Visits only: discharge outcome, as text"
* participant 0..1 MS
* participant ^short = "Encounters only: the provider"
* participant.individual 1..1 MS
* participant.individual only Reference(HispEhrPractitioner)
* location 0..1 MS
* location ^short = "Encounters only: the department (Location dep-{uid})"
* location.location only Reference(HispEhrLocation)
* partOf MS
* partOf only Reference(HispEhrEncounter)
* partOf ^short = "Encounters only: the visit"
