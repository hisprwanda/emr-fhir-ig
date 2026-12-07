Profile: HispEhrCondition
Parent: Condition
Id: hisp-ehr-condition
Title: "HISP EHR Condition"
Description: "A diagnosis recorded in a visit or encounter. A ruled-out diagnosis is sent with verificationStatus refuted and no clinicalStatus."
* ^status = #draft
* insert EhrResource
* extension contains HispEhrConditionCaseStatusExtension named caseStatus 0..1 MS
* clinicalStatus MS
* clinicalStatus = $condition-clinical#active
* clinicalStatus ^short = "active; absent for a ruled-out diagnosis"
* verificationStatus 1..1 MS
* verificationStatus from HispEhrConditionVerificationStatus (required)
* category 1..1 MS
* category = $condition-category#encounter-diagnosis
* code 1..1 MS
* code from HispEhrConditionCodes (extensible)
* insert LocalConceptCoding(code, 1)
* subject 1..1 MS
* subject only Reference(HispEhrPatient)
* encounter MS
* encounter only Reference(HispEhrEncounter)
* onset[x] only dateTime
* onset[x] MS
* onset[x] ^short = "When the diagnosis was first made"
* recordedDate MS
