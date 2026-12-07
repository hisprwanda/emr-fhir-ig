Profile: HispEhrLocation
Parent: Location
Id: hisp-ehr-location
Title: "HISP EHR Location"
Description: "A facility (id = facility uid), a department (id dep-{uid}) or a ward (id ward-{uid}). Wards are partOf their facility Location."
* ^status = #draft
* insert EhrResource
* identifier[source] ^short = "EHR uid; kind facility, department or ward"
* status 1..1 MS
* name 1..1 MS
* description MS
* mode 1..1 MS
* mode = #instance
* physicalType MS
* physicalType ^short = "si (site) for a facility, wa (ward) for a ward; none for a department"
* address 0..1 MS
* address ^short = "Facility locations only"
* managingOrganization 1..1 MS
* managingOrganization only Reference(HispEhrOrganization)
* partOf MS
* partOf only Reference(HispEhrLocation)
* partOf ^short = "Wards only: the facility Location"
