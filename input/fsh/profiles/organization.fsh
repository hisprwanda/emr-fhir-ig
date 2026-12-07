Profile: HispEhrOrganization
Parent: Organization
Id: hisp-ehr-organization
Title: "HISP EHR Organization"
Description: "A health facility of the EHR (health_facility)."
* ^status = #draft
* insert EhrResource
* identifier contains facilityCode 1..1 MS and nationalFacilityId 0..1 MS
* identifier[facilityCode] ^short = "The EHR facility code"
* identifier[facilityCode].use = #usual
* identifier[facilityCode].system 1..1
* identifier[facilityCode].system = "https://fhir.hisprwanda.org/ehr/sid/facility-code"
* identifier[facilityCode].value 1..1
* identifier[nationalFacilityId] ^short = "The id in the national facility registry"
* identifier[nationalFacilityId].use = #official
* identifier[nationalFacilityId].system 1..1
* identifier[nationalFacilityId].system = "https://fhir.hisprwanda.org/ehr/sid/national-facility-id"
* identifier[nationalFacilityId].value 1..1
* active 1..1 MS
* type 0..1 MS
* type ^short = "Facility type, as text"
* name 1..1 MS
* alias 0..1 MS
* alias ^short = "The facility title, when it differs from the name"
* address 0..1 MS
