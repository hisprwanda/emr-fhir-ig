Profile: HispEhrPractitioner
Parent: Practitioner
Id: hisp-ehr-practitioner
Title: "HISP EHR Practitioner"
Description: "A provider of the EHR (provider and person)."
* ^status = #draft
* insert EhrResource
* identifier contains licence 0..1 MS
* identifier[licence] ^short = "Licence number, in the system of the licensing body or the EHR default system"
* identifier[licence].use = #official
* identifier[licence].type = $v2-0203#MD
* identifier[licence].system 1..1 MS
* identifier[licence].value 1..1 MS
* identifier[licence].period.end MS
* identifier[licence].period.end ^short = "Licence expiry date"
* active 1..1 MS
* name 0..1 MS
* telecom MS
* gender MS

Profile: HispEhrPractitionerRole
Parent: PractitionerRole
Id: hisp-ehr-practitioner-role
Title: "HISP EHR PractitionerRole"
Description: "A provider's role at one facility (provider_facilities). The id is {providerUid}-{facilityUid}."
* ^status = #draft
* insert EhrResource
* active 1..1 MS
* practitioner 1..1 MS
* practitioner only Reference(HispEhrPractitioner)
* organization 1..1 MS
* organization only Reference(HispEhrOrganization)
* specialty 0..1 MS
* specialty ^short = "Specialisation, as text"
