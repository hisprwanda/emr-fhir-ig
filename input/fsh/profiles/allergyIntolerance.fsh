Profile: HispEhrAllergyIntolerance
Parent: AllergyIntolerance
Id: hisp-ehr-allergy-intolerance
Title: "HISP EHR AllergyIntolerance"
Description: "A patient allergy."
* ^status = #draft
* insert EhrResource
* clinicalStatus 1..1 MS
* verificationStatus 1..1 MS
* verificationStatus = $allergy-verification#confirmed
* category 0..1 MS
* criticality MS
* criticality ^short = "high for severe or life-threatening, else low"
* code 1..1 MS
* insert LocalConceptCoding(code, 1)
* patient MS
* patient only Reference(HispEhrPatient)
* onset[x] only dateTime
* onset[x] MS
* recordedDate MS
* note MS
* reaction 0..1 MS
* reaction.manifestation MS
* reaction.manifestation ^short = "The reaction, as text"
* reaction.severity MS
